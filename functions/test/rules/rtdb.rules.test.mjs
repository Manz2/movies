// Security-Rules-Tests für die Realtime Database (Phase 0 Hotfix).
// Ausführen: npm run test:rules (startet den Database-Emulator mit Projekt demo-movies).
import { initializeTestEnvironment, assertSucceeds, assertFails } from '@firebase/rules-unit-testing';
import { ref, get, set } from 'firebase/database';
import { readFileSync } from 'node:fs';

const rules = readFileSync(process.argv[2], 'utf8');
const env = await initializeTestEnvironment({
  projectId: 'demo-movies',
  database: { rules, host: '127.0.0.1', port: 9000 },
});
const alice = env.authenticatedContext('alice').database();
const bob = env.authenticatedContext('bob').database();
const anon = env.unauthenticatedContext().database();
// Reihenfolge ist relevant: der erste Schreibvorgang legt Daten für die Lese-Checks an.
const checks = [
  ['owner write own movie', () => assertSucceeds(set(ref(alice, 'users/alice/movies/m1'), { title: 'Batman' }))],
  ['owner read own subtree', () => assertSucceeds(get(ref(alice, 'users/alice')))],
  ['owner write own watchlist', () => assertSucceeds(set(ref(alice, 'users/alice/watchlists/w1'), { name: 'x' }))],
  ['owner write notifications', () => assertSucceeds(set(ref(alice, 'users/alice/notifications/tok/1_movie'), { id: '1' }))],
  ['owner initializeUserData (set userRef)', () => assertSucceeds(set(ref(alice, 'users/alice'), { movies: {}, watchlists: {} }))],
  ['other user read', () => assertFails(get(ref(bob, 'users/alice')))],
  ['other user write', () => assertFails(set(ref(bob, 'users/alice/movies/m2'), { title: 'x' }))],
  ['unauth read', () => assertFails(get(ref(anon, 'users/alice')))],
  ['unauth write', () => assertFails(set(ref(anon, 'users/alice/movies/m3'), { title: 'x' }))],
  ['read users root', () => assertFails(get(ref(alice, 'users')))],
  ['read db root', () => assertFails(get(ref(alice, '/')))],
  ['write top-level movies', () => assertFails(set(ref(alice, 'movies/x'), { a: 1 }))],
];
let failed = 0;
for (const [name, fn] of checks) {
  try { await fn(); console.log('PASS', name); } catch (e) { failed++; console.log('FAIL', name, e.message); }
}
await env.cleanup();
console.log(failed ? `${failed} failed` : 'all passed');
process.exit(failed ? 1 : 0);
