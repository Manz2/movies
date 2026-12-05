import assert from 'node:assert/strict';
import { execFile } from 'node:child_process';
import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { promisify } from 'node:util';
import { test } from 'node:test';
import { deleteApp, initializeApp } from 'firebase-admin/app';
import { getDatabase } from 'firebase-admin/database';
import { getFirestore } from 'firebase-admin/firestore';
import { onUserDeleted } from '../../lib/users/onUserDeleted.js';

const projectId = 'demo-movies';
const local = /^(127\.0\.0\.1|localhost):\d+$/;
assert.match(process.env.FIREBASE_DATABASE_EMULATOR_HOST ?? '', local);
assert.match(process.env.FIRESTORE_EMULATOR_HOST ?? '', local);
const app = initializeApp({ projectId, databaseURL: `https://${projectId}.firebaseio.com` });
const database = getDatabase(app);
const firestore = getFirestore(app);
const fixture = JSON.parse(await readFile(new URL('../fixtures/rtdb-anonymized.json', import.meta.url), 'utf8'));
const script = fileURLToPath(new URL('../../lib/migration/migrate-rtdb-to-firestore.js', import.meta.url));

async function run(mode) {
  const { stdout } = await promisify(execFile)(process.execPath, [script, '--project', projectId, mode], { timeout: 30_000 });
  return JSON.parse(stdout);
}

test('fixture migration is read-only in RTDB, idempotent and refreshes the Firestore snapshot', { timeout: 120_000 }, async () => {
  try {
    await database.ref().set(fixture);
    const source = (await database.ref().once('value')).val();
    const userA = firestore.doc('users/fixture-a');
    const userB = firestore.doc('users/fixture-b');
    const film = userA.collection('library').doc('movie_268');
    const watchlist = userA.collection('watchlists').doc('demo-list');
    const alert = userA.collection('alerts').doc('movie_268');
    const userBFilm = userB.collection('library').doc('movie_268');
    const firestoreOnly = userB.collection('library').doc('movie_123');
    await firestoreOnly.set({ title: 'Firestore only' });
    await userB.set({ settings: { defaultSort: 'title', ascending: true } });

    const firstReport = await run('--dry-run');
    assert.equal(firstReport.upserts, 6);
    assert.deepEqual(firstReport.legacyRootNodes, { junk: 1, movies: 1, watchlists: 1 });
    assert.equal(firstReport.users['fixture-a'].invalid, 1);
    assert.equal(firstReport.users['fixture-a'].duplicates, 3);
    assert.equal((await film.get()).exists, false);
    assert.equal((await firestore.collectionGroup('_rtdbMigration').get()).size, 0);

    await run('--apply');
    const mappedFilm = (await film.get()).data();
    assert.equal(mappedFilm.privateRating, 4.5);
    assert.equal(mappedFilm.addedAt.toDate().toISOString(), '2023-02-01T10:00:00.000Z');
    assert.equal(mappedFilm.summary.title, 'Example Film (newer)');
    assert.equal((await watchlist.collection('items').doc('movie_268').get()).get('title'), 'Example Film');
    assert.deepEqual((await alert.get()).get('tokens'), ['fixture-token-a', 'fixture-token-b']);
    assert.equal((await userBFilm.get()).get('summary.title'), "Other user's film");
    const secondReport = await run('--apply');
    assert.equal(secondReport.deletes, 0);
    assert.deepEqual((await film.get()).data(), mappedFilm);
    assert.equal((await firestore.collectionGroup('_rtdbMigration').get()).size, 6);
    assert.deepEqual((await database.ref().once('value')).val(), source);

    await database.ref('users/fixture-a/notifications/fixture-token-a').remove();
    await database.ref('users/fixture-b').remove();
    const updateReport = await run('--dry-run');
    assert.equal(updateReport.deletes, 1);
    assert.ok((await userBFilm.get()).exists);
    await run('--apply');
    assert.deepEqual((await alert.get()).get('tokens'), ['fixture-token-b']);
    assert.equal((await userBFilm.get()).exists, false);
    assert.ok((await firestoreOnly.get()).exists);
    assert.equal((await userB.get()).get('settings.defaultSort'), 'title');

    // The trigger handler uses the real Admin SDK against both emulators.
    // No parent Firestore document is needed to recursively delete the descendants.
    await onUserDeleted.run({ uid: 'fixture-a' }, {});
    await onUserDeleted.run({ uid: 'fixture-a' }, {});
    assert.equal((await watchlist.collection('items').doc('movie_268').get()).exists, false);
    assert.equal((await userA.collection('library').get()).size, 0);
    assert.equal((await userA.collection('alerts').get()).size, 0);
    assert.equal((await userA.collection('_rtdbMigration').get()).size, 0);
    assert.equal((await database.ref('users/fixture-a').once('value')).exists(), false);
    assert.ok((await database.ref('watchlists').once('value')).exists());
    assert.ok((await firestoreOnly.get()).exists);
  } finally {
    await deleteApp(app);
  }
});
