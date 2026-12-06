import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { after, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, disableNetwork, doc, enableNetwork, getDoc, getDocFromCache,
  getDocs, setDoc, Timestamp, updateDoc, writeBatch,
} from 'firebase/firestore';

const env = await initializeTestEnvironment({
  projectId: 'demo-movies',
  firestore: { rules: readFileSync(new URL('../../../firestore.rules', import.meta.url), 'utf8') },
});
after(() => env.cleanup());

const owner = env.authenticatedContext('rules-owner').firestore();
const stranger = env.authenticatedContext('rules-stranger').firestore();
const anonymous = env.unauthenticatedContext().firestore();
const time = Timestamp.fromMillis(123);
const userPath = 'users/rules-owner';
const media = { type: 'movie', tmdbId: 268 };
const settings = { defaultSort: 'added', ascending: true, currentWatchlistId: 'w1' };
const library = {
  ...media, privateRating: 4.5, addedAt: time, updatedAt: time,
  summary: { title: 'Example', posterPath: '/foo.jpg', genreIds: [28], voteAverage: 7.5 },
};
const item = { ...media, title: 'Example', posterPath: null, addedAt: time };
const alert = { ...media, title: 'Example', tokens: ['one:token', 'two:token'], createdAt: time };
const watchlist = { name: 'Example', createdAt: time };
const documents = {
  [userPath]: { settings },
  [`${userPath}/library/movie_268`]: library,
  [`${userPath}/watchlists/w1`]: watchlist,
  [`${userPath}/watchlists/w1/items/movie_268`]: item,
  [`${userPath}/alerts/movie_268`]: alert,
};

for (const [path, data] of Object.entries(documents)) {
  test(`owner access and tenant isolation: ${path}`, async () => {
    const ownDoc = doc(owner, path);
    const parent = path.includes('/items/') ? ownDoc.parent.parent : null;
    if (parent) await assertSucceeds(setDoc(parent, watchlist));
    await assertSucceeds(setDoc(ownDoc, data));
    await assertSucceeds(getDoc(ownDoc));
    for (const outsider of [stranger, anonymous]) {
      const target = doc(outsider, path);
      await assertFails(getDoc(target));
      await assertFails(setDoc(target, data));
      await assertFails(deleteDoc(target));
    }
    await assertSucceeds(deleteDoc(ownDoc));
    if (parent) await assertSucceeds(deleteDoc(parent));
  });
}

test('watchlist item writes require an existing parent, and orphan cleanup is allowed', async () => {
  const parent = doc(owner, userPath, 'watchlists/parent-check');
  const ref = doc(collection(parent, 'items'), 'movie_268');
  await assertFails(setDoc(ref, item));
  await assertSucceeds(setDoc(parent, watchlist));
  await assertSucceeds(setDoc(ref, item));
  await assertSucceeds(updateDoc(ref, { title: 'Updated' }));
  await assertSucceeds(deleteDoc(parent));
  await assertFails(updateDoc(ref, { title: 'Orphan' }));
  await assertSucceeds(getDoc(ref));
  await assertSucceeds(deleteDoc(ref));
});

test('watchlist undo queues the parent before a separate batch of items', async () => {
  const db = env.authenticatedContext('restore-owner').firestore();
  const parent = doc(db, 'users/restore-owner/watchlists/restored');
  const entries = Array.from({ length: 25 }, (_, index) => {
    const tmdbId = index + 1;
    return [doc(parent, 'items', `movie_${tmdbId}`), { ...item, tmdbId }];
  });
  const combined = writeBatch(db);
  combined.set(parent, watchlist);
  combined.set(...entries[0]);
  await assertFails(combined.commit());
  assert.equal((await getDoc(parent)).exists(), false);

  await setDoc(parent, watchlist);
  const original = writeBatch(db);
  for (const [ref, data] of entries) original.set(ref, data);
  const uncached = doc(parent, 'items', 'movie_42');
  const uncachedData = { ...item, tmdbId: 42 };
  original.set(uncached, uncachedData);
  await original.commit();

  await disableNetwork(db);
  const writes = [];
  try {
    const deletion = writeBatch(db).delete(parent);
    for (const [ref] of entries) deletion.delete(ref);
    writes.push(deletion.commit());
    assert.equal((await getDocFromCache(parent)).exists(), false);

    writes.push(setDoc(parent, watchlist));
    const restoreItems = writeBatch(db);
    for (const [ref, data] of entries) restoreItems.set(ref, data);
    writes.push(restoreItems.commit());
    assert.deepEqual((await getDocFromCache(parent)).data(), watchlist);
    assert.deepEqual((await getDocFromCache(entries[0][0])).data(), entries[0][1]);
  } finally {
    await enableNetwork(db);
    await Promise.all(writes);
  }
  assert.deepEqual((await getDoc(parent)).data(), watchlist);
  assert.equal((await getDocs(collection(parent, 'items'))).size, entries.length + 1);
  assert.deepEqual((await getDoc(uncached)).data(), uncachedData);
});

test('collection queries stay inside the owner subtree', async () => {
  for (const path of ['library', 'watchlists', 'watchlists/w1/items', 'alerts']) {
    await assertSucceeds(getDocs(collection(owner, userPath, path)));
    await assertFails(getDocs(collection(stranger, userPath, path)));
    await assertFails(getDocs(collection(anonymous, userPath, path)));
  }
  await assertFails(getDocs(collection(owner, 'users')));
});

test('unknown paths, including migration metadata, are inaccessible to clients', async () => {
  for (const path of ['movies/movie_268', `${userPath}/unknown/example`, `${userPath}/_rtdbMigration/example`]) {
    await assertFails(getDoc(doc(owner, path)));
    await assertFails(setDoc(doc(owner, path), {}));
  }
});

test('library rejects invalid values on create and update', async () => {
  const ref = doc(owner, userPath, 'library/movie_268');
  for (const data of [
    { ...library, privateRating: -0.01 }, { ...library, privateRating: 5.01 },
    { ...library, privateRating: '4' }, { ...library, privateRating: NaN }, { ...library, addedAt: 123 },
    { ...library, tmdbId: 0 }, { ...library, tmdbId: '268' }, { ...library, tmdbId: 268.5 },
    { ...library, type: 'tv' }, { ...library, type: 'person' }, { ...library, actor: 'extra' },
    { ...library, summary: { ...library.summary, genreIds: ['28'] } },
    { ...library, summary: { ...library.summary, genreIds: [28, 0] } },
    { ...library, summary: { ...library.summary, genreIds: [28, 12, 16, 18, 27, 35, 36, 37, 53, 80, '99'] } },
    { ...library, summary: { ...library.summary, genreIds: [28, 12, 16, 18, 27, 35, 36, 37, 53, 80, 99] } },
    { ...library, summary: { ...library.summary, genreIds: [28, 12, 16, 18, 27, 35, 36, 37, 53, 28.5] } },
    { ...library, summary: { ...library.summary, genreIds: 28 } },
    { ...library, summary: { ...library.summary, posterPath: 'https://example.test/a.jpg' } },
    { ...library, summary: { ...library.summary, tmdbFetchedAt: '2025' } },
    { ...library, summary: { ...library.summary, voteAverage: 11 } },
    { ...library, summary: { ...library.summary, cast: [] } },
    { ...library, summary: { title: 'Example' } },
  ]) await assertFails(setDoc(ref, data));
  await assertFails(setDoc(doc(owner, userPath, 'library/movie_0268'), library));
  await assertSucceeds(setDoc(ref, { ...library, privateRating: 0 }));
  // Unknown (e.g. newly introduced) TMDB genre IDs and up to 10 genres are allowed.
  await assertSucceeds(setDoc(ref, { ...library, summary: { ...library.summary, genreIds: [] } }));
  await assertSucceeds(setDoc(ref, {
    ...library, summary: { ...library.summary, genreIds: [99999, 12, 16, 18, 27, 35, 36, 37, 53, 80] },
  }));
  await assertSucceeds(setDoc(ref, { ...library, privateRating: 0 }));
  await assertSucceeds(updateDoc(ref, { privateRating: 5, 'summary.tmdbFetchedAt': time }));
  await assertFails(updateDoc(ref, { privateRating: 6 }));
  await assertFails(updateDoc(ref, { 'summary.director': 'extra' }));
});

test('settings need no sort fields, and documents that still have them stay updatable', async () => {
  const ref = doc(owner, userPath);
  await assertSucceeds(setDoc(ref, { settings: {} }));
  await assertSucceeds(deleteDoc(ref));
  await assertSucceeds(setDoc(ref, { settings: { currentWatchlistId: 'w1' } }, { merge: true }));

  // A document written before ADR-0020 keeps its sort fields through the app's merge write.
  await env.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), userPath), { settings });
  });
  await assertSucceeds(setDoc(ref, { settings: { currentWatchlistId: 'w2' } }, { merge: true }));
  await assertSucceeds(updateDoc(ref, { 'settings.currentWatchlistId': null }));
  assert.deepEqual((await getDoc(ref)).data(), { settings: { ...settings, currentWatchlistId: null } });
  await assertFails(updateDoc(ref, { 'settings.defaultSort': 'Titel' }));
  await assertSucceeds(deleteDoc(ref));
});

test('settings, watchlists, items and alerts validate their own fields', async () => {
  await assertSucceeds(setDoc(doc(owner, userPath), {}));
  for (const badSettings of [
    { ...settings, ascending: 'true' }, { ...settings, defaultSort: 'Titel' },
    { ...settings, currentWatchlistId: 7 }, { ...settings, unknown: true },
  ]) await assertFails(setDoc(doc(owner, userPath), { settings: badSettings }));
  await assertFails(setDoc(doc(owner, userPath), { name: 'unexpected' }));
  await assertFails(setDoc(doc(owner, userPath, 'watchlists/w1'), { name: 'missing timestamp' }));
  await assertFails(setDoc(doc(owner, userPath, 'watchlists/w1'), { ...watchlist, entries: [] }));
  const parent = doc(owner, userPath, 'watchlists/item-validation');
  await assertSucceeds(setDoc(parent, watchlist));
  await assertFails(setDoc(doc(collection(parent, 'items'), 'tv_268'), item));
  await assertFails(setDoc(doc(collection(parent, 'items'), 'movie_268'), { ...item, title: 9 }));
  await assertSucceeds(deleteDoc(parent));
  await assertFails(setDoc(doc(owner, userPath, 'alerts/movie_269'), alert));
  const alertRef = doc(owner, userPath, 'alerts/movie_268');
  for (const tokens of ['token', ['valid', 42], [null], [{ value: 'token' }], [''], ['a b'], ['a\tb']]) {
    await assertFails(setDoc(alertRef, { ...alert, tokens }));
  }
  await assertSucceeds(setDoc(alertRef, { ...alert, tokens: [] }));
});

test('aiUsage counters are neither readable nor writable for clients, only the Function writes them', async () => {
  const path = `${userPath}/aiUsage/2026-12-06`;
  await env.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), path), { count: 1 });
  });
  for (const client of [owner, stranger, anonymous]) {
    await assertFails(getDoc(doc(client, path)));
    await assertFails(setDoc(doc(client, path), { count: 0 }));
    await assertFails(updateDoc(doc(client, path), { count: 0 }));
    await assertFails(deleteDoc(doc(client, path)));
    await assertFails(getDocs(collection(client, userPath, 'aiUsage')));
  }
});
