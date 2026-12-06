import type { Firestore } from "firebase-admin/firestore";
import { HttpsError } from "firebase-functions/v2/https";

export const DAILY_LIMIT = 30;

/** Tagesschlüssel `JJJJ-MM-TT` in der Zeitzone der Nutzer. */
export function usageDayKey(now: Date): string {
  return new Intl.DateTimeFormat("en-CA", {
    timeZone: "Europe/Berlin",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).format(now);
}

/**
 * Zählt einen Aufruf in `users/{uid}/aiUsage/{Tag}` und wirft
 * `resource-exhausted`, wenn das Tageslimit erreicht ist.
 */
export async function consumeDailyQuota(
  firestore: Firestore,
  uid: string,
  now: Date,
  limit: number = DAILY_LIMIT,
): Promise<void> {
  const ref = firestore
    .collection("users")
    .doc(uid)
    .collection("aiUsage")
    .doc(usageDayKey(now));
  await firestore.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(ref);
    const raw: unknown = snapshot.exists ? snapshot.get("count") : 0;
    const count = typeof raw === "number" ? raw : 0;
    if (count >= limit) {
      throw new HttpsError("resource-exhausted", "Tageslimit für die KI-Suche erreicht");
    }
    transaction.set(ref, { count: count + 1 }, { merge: true });
  });
}
