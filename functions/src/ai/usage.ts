import type { Firestore } from "firebase-admin/firestore";
import { HttpsError } from "firebase-functions/v2/https";

export const DAILY_LIMIT = 30;

function positiveInt(raw: string | undefined): number | undefined {
  const text = raw?.trim();
  if (!text || !/^\d+$/.test(text)) return undefined;
  const value = Number(text);
  return Number.isSafeInteger(value) && value > 0 ? value : undefined;
}

/**
 * Tageslimit eines Nutzers: `AI_LIMIT_OVERRIDES` (`uid=500,uid2=100`) vor
 * `AI_DAILY_LIMIT` vor {@link DAILY_LIMIT}. Ungültige Einträge werden
 * übergangen, ein Tippfehler in der Konfiguration sperrt also niemanden aus
 * und hebt kein Limit unbemerkt auf.
 */
export function resolveDailyLimit(uid: string, env: NodeJS.ProcessEnv = process.env): number {
  for (const entry of (env.AI_LIMIT_OVERRIDES ?? "").split(",")) {
    const [key, value] = entry.split("=").map((part) => part.trim());
    if (key === uid) {
      const override = positiveInt(value);
      if (override !== undefined) return override;
    }
  }
  return positiveInt(env.AI_DAILY_LIMIT) ?? DAILY_LIMIT;
}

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
