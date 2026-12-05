import { createHash } from "node:crypto";
import { deleteApp, initializeApp } from "firebase-admin/app";
import { getDatabase } from "firebase-admin/database";
import { getFirestore, type Firestore, type WriteBatch } from "firebase-admin/firestore";
import { mapRtdb } from "./rtdb-mapping";

const migrationCollection = "_rtdbMigration";
const prodProject = "movies-1430c";
const prodDatabase = "https://movies-1430c-default-rtdb.europe-west1.firebasedatabase.app";

function markerId(path: string) {
  return createHash("sha256").update(path).digest("hex");
}

async function migrate(firestore: Firestore, root: unknown, dryRun: boolean) {
  const { documents, report } = mapRtdb(root);
  const markers = await firestore.collectionGroup(migrationCollection).get();
  const stale: { path: string; marker: string }[] = [];
  let retained = 0;
  for (const marker of markers.docs) {
    const user = marker.ref.parent.parent;
    const relativePath: unknown = marker.get("relativePath");
    if (!user || user.parent.path !== "users" || typeof relativePath !== "string"
      || !/^(library\/[^/]+|alerts\/[^/]+|watchlists\/[^/]+(\/items\/[^/]+)?)$/.test(relativePath)) {
      throw new Error("Invalid migration marker");
    }
    const path = `${user.path}/${relativePath}`;
    if (marker.id !== markerId(path)) throw new Error("Invalid migration marker ID");
    if (documents.has(path)) continue;
    if (report.invalidUsers || report.users[user.id]?.invalid) retained++;
    else stale.push({ path, marker: marker.ref.path });
  }

  console.log(JSON.stringify({ dryRun, ...report, upserts: documents.size, deletes: stale.length, retained }, null, 2));
  if (dryRun) return;

  // Keep the destination and its provenance atomic. A new run can resume after any committed batch.
  let batch = firestore.batch();
  let pairs = 0;
  async function flush() {
    if (pairs === 0) return;
    await batch.commit();
    batch = firestore.batch();
    pairs = 0;
  }
  async function enqueue(write: (batch: WriteBatch) => void) {
    write(batch);
    if (++pairs === 200) await flush();
  }
  for (const [path, data] of documents) {
    const [, uid = "", ...parts] = path.split("/");
    const marker = firestore.doc(`users/${uid}/${migrationCollection}/${markerId(path)}`);
    await enqueue(batch => {
      batch.set(firestore.doc(path), data);
      batch.set(marker, { relativePath: parts.join("/") });
    });
  }
  for (const { path, marker } of stale) {
    await enqueue(batch => {
      batch.delete(firestore.doc(path));
      batch.delete(firestore.doc(marker));
    });
  }
  await flush();
}

async function main(args: string[]) {
  const [projectFlag, projectId, mode] = args;
  if (args.length !== 3 || projectFlag !== "--project" || !projectId
    || (mode !== "--dry-run" && mode !== "--apply")) {
    throw new Error("Usage: npm run migrate:rtdb -- --project <demo-*|movies-1430c> <--dry-run|--apply>");
  }
  const hosts = [process.env.FIREBASE_DATABASE_EMULATOR_HOST, process.env.FIRESTORE_EMULATOR_HOST];
  const emulator = /^demo-[a-z0-9-]+$/.test(projectId);
  if (emulator ? !hosts.every(host => host && /^(127\.0\.0\.1|localhost):\d+$/.test(host))
    : projectId !== prodProject || hosts.some(host => host !== undefined)) {
    throw new Error("Use both local emulators with a demo project, or an explicit production project without emulator hosts");
  }
  const databaseURL = emulator ? `https://${projectId}.firebaseio.com` : prodDatabase;
  const app = initializeApp({ projectId, databaseURL });
  try {
    const snapshot = await getDatabase(app).ref().once("value");
    const root: unknown = snapshot.val();
    await migrate(getFirestore(app), root, mode === "--dry-run");
  } finally {
    await deleteApp(app);
  }
}

void main(process.argv.slice(2)).catch((error: unknown) => {
  console.error(error instanceof Error ? error.message : "Migration failed");
  process.exitCode = 1;
});
