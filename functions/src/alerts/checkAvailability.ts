import {
  FieldValue,
  getFirestore,
  type DocumentReference,
} from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import * as logger from "firebase-functions/logger";
import { onSchedule } from "firebase-functions/v2/scheduler";

import {
  fetchFlatrateAvailability,
  type FlatrateAvailability,
  type TmdbRequestOptions,
} from "../lib/tmdb";

type MediaType = "movie" | "tv";

interface ParsedMediaRef {
  type: MediaType;
  tmdbId: number;
  key: string;
}

interface AlertRecord {
  ref: DocumentReference;
  media: ParsedMediaRef;
  title: string;
  tokens: string[];
}

export interface CheckAvailabilitySummary {
  uniqueTitlesChecked: number;
  alertsChecked: number;
  sentPushes: number;
  removedInvalidTokens: number;
  deletedAlerts: number;
  cleanedEmptyAlerts: number;
  errors: number;
}

export interface CheckAvailabilityOptions {
  /** Maximale parallele TMDB-Anfragen (Standard: 8). */
  concurrency?: number;
  /** Optionen für TMDB-Retry/Backoff (z. B. injiziertes `sleep` in Tests). */
  tmdbOptions?: TmdbRequestOptions;
}

const DEFAULT_CONCURRENCY = 8;
const FCM_MULTICAST_LIMIT = 500;
const JUSTWATCH_ATTRIBUTION = "(Daten: JustWatch)";

const INVALID_TOKEN_ERROR_CODES = new Set<string>([
  "messaging/registration-token-not-registered",
  "messaging/invalid-registration-token",
]);

function maskToken(token: string): string {
  if (token.length < 16) return "[redacted]";
  return `${token.slice(0, 8)}…`;
}

function parseMediaRef(
  docId: string,
  data: Record<string, unknown>,
): ParsedMediaRef | null {
  const rawType = data.type;
  const rawId = data.tmdbId;
  if (
    (rawType === "movie" || rawType === "tv") &&
    typeof rawId === "number" &&
    Number.isInteger(rawId) &&
    rawId > 0
  ) {
    return { type: rawType, tmdbId: rawId, key: `${rawType}_${rawId}` };
  }

  const match = /^(movie|tv)_([1-9]\d*)$/.exec(docId);
  if (match) {
    const type = match[1] as MediaType;
    const tmdbId = Number(match[2]);
    return { type, tmdbId, key: `${type}_${tmdbId}` };
  }

  return null;
}

function extractTokens(rawTokens: unknown): string[] {
  if (!Array.isArray(rawTokens)) return [];
  const seen = new Set<string>();
  const tokens: string[] = [];
  for (const item of rawTokens) {
    if (typeof item !== "string") continue;
    const trimmed = item.trim();
    if (trimmed.length === 0 || seen.has(trimmed)) continue;
    seen.add(trimmed);
    tokens.push(trimmed);
  }
  return tokens;
}

function extractTitle(rawTitle: unknown): string {
  if (typeof rawTitle === "string" && rawTitle.trim().length > 0) {
    return rawTitle.trim();
  }
  return "Ein vorgemerkter Titel";
}

function buildNotificationBody(providerNames: string[]): string {
  if (providerNames.length > 0) {
    return `Ab sofort zum Streamen bei ${providerNames.join(", ")} verfügbar! ${JUSTWATCH_ATTRIBUTION}`;
  }
  return `Ab sofort zum Streamen verfügbar! ${JUSTWATCH_ATTRIBUTION}`;
}

function chunk<T>(items: readonly T[], size: number): T[][] {
  const chunks: T[][] = [];
  for (let i = 0; i < items.length; i += size) {
    chunks.push(items.slice(i, i + size));
  }
  return chunks;
}

/**
 * Führt `worker` über alle Einträge mit begrenzter Parallelität aus.
 */
export async function runWithConcurrency<T>(
  items: readonly T[],
  concurrency: number,
  worker: (item: T) => Promise<void>,
): Promise<void> {
  if (items.length === 0) return;
  const limit = Math.max(1, Math.min(concurrency, items.length));
  let nextIndex = 0;

  async function runWorker(): Promise<void> {
    while (nextIndex < items.length) {
      const currentIndex = nextIndex;
      nextIndex += 1;
      const item = items[currentIndex];
      if (item !== undefined) {
        await worker(item);
      }
    }
  }

  await Promise.all(Array.from({ length: limit }, () => runWorker()));
}

async function notifyAlert(
  alert: AlertRecord,
  availability: FlatrateAvailability,
  summary: CheckAvailabilitySummary,
): Promise<void> {
  const messaging = getMessaging();
  const invalidTokens: string[] = [];
  let hasSuccess = false;

  const notification = {
    title: `${alert.title} jetzt verfügbar!`,
    body: buildNotificationBody(availability.providerNames),
  };
  const data = {
    type: alert.media.type,
    id: String(alert.media.tmdbId),
  };

  for (const tokenBatch of chunk(alert.tokens, FCM_MULTICAST_LIMIT)) {
    try {
      const batchResponse = await messaging.sendEach(
        tokenBatch.map((token) => ({
          token,
          data,
          notification,
        })),
      );

      for (let i = 0; i < batchResponse.responses.length; i += 1) {
        const sendResponse = batchResponse.responses[i];
        const token = tokenBatch[i];
        if (!sendResponse || token === undefined) continue;

        if (sendResponse.success) {
          hasSuccess = true;
          summary.sentPushes += 1;
          continue;
        }

        const errorCode = sendResponse.error?.code;
        if (errorCode !== undefined && INVALID_TOKEN_ERROR_CODES.has(errorCode)) {
          invalidTokens.push(token);
          logger.info("Ungültiges FCM-Token erkannt", {
            mediaKey: alert.media.key,
            token: maskToken(token),
            code: errorCode,
          });
        } else {
          summary.errors += 1;
          logger.error("FCM-Versand fehlgeschlagen", {
            mediaKey: alert.media.key,
            token: maskToken(token),
            code: errorCode ?? "unknown",
            message: sendResponse.error?.message ?? "Unbekannter FCM-Fehler",
          });
        }
      }
    } catch (error) {
      summary.errors += 1;
      logger.error("FCM-Multicast fehlgeschlagen", {
        mediaKey: alert.media.key,
        tokenCount: tokenBatch.length,
        message: error instanceof Error ? error.message : "Unbekannter Fehler",
      });
    }
  }

  if (hasSuccess) {
    try {
      await alert.ref.delete();
      summary.deletedAlerts += 1;
      summary.removedInvalidTokens += invalidTokens.length;
    } catch (error) {
      summary.errors += 1;
      logger.error("Erledigten Alert konnte nicht gelöscht werden", {
        mediaKey: alert.media.key,
        message: error instanceof Error ? error.message : "Unbekannter Fehler",
      });
    }
    return;
  }

  if (invalidTokens.length > 0) {
    try {
      await alert.ref.update({
        tokens: FieldValue.arrayRemove(...invalidTokens),
      });
      summary.removedInvalidTokens += invalidTokens.length;
    } catch (error) {
      summary.errors += 1;
      logger.error("Ungültige Tokens konnten nicht entfernt werden", {
        mediaKey: alert.media.key,
        message: error instanceof Error ? error.message : "Unbekannter Fehler",
      });
    }
  }
}

export async function runCheckAvailability(
  options: CheckAvailabilityOptions = {},
): Promise<CheckAvailabilitySummary | null> {
  const apiKey = process.env.TMDB_API_KEY;
  if (!apiKey) {
    // Ohne Key würde jeder Titel einzeln mit HTTP 401 scheitern.
    logger.error("TMDB_API_KEY fehlt (functions/.env) – Lauf abgebrochen");
    return null;
  }

  const summary: CheckAvailabilitySummary = {
    uniqueTitlesChecked: 0,
    alertsChecked: 0,
    sentPushes: 0,
    removedInvalidTokens: 0,
    deletedAlerts: 0,
    cleanedEmptyAlerts: 0,
    errors: 0,
  };

  const snapshot = await getFirestore().collectionGroup("alerts").get();
  const alertsByMediaKey = new Map<string, { media: ParsedMediaRef; alerts: AlertRecord[] }>();

  for (const doc of snapshot.docs) {
    const rawData = doc.data() as Record<string, unknown>;
    const tokens = extractTokens(rawData.tokens);

    if (tokens.length === 0) {
      try {
        await doc.ref.delete();
        summary.cleanedEmptyAlerts += 1;
      } catch (error) {
        summary.errors += 1;
        logger.error("Leeren Alert konnte nicht bereinigt werden", {
          docId: doc.id,
          message: error instanceof Error ? error.message : "Unbekannter Fehler",
        });
      }
      continue;
    }

    const media = parseMediaRef(doc.id, rawData);
    if (!media) {
      summary.errors += 1;
      logger.error("Ungültige MediaRef im Alert-Dokument", { docId: doc.id });
      continue;
    }

    const record: AlertRecord = {
      ref: doc.ref,
      media,
      title: extractTitle(rawData.title),
      tokens,
    };

    summary.alertsChecked += 1;
    const existingGroup = alertsByMediaKey.get(media.key);
    if (existingGroup) {
      existingGroup.alerts.push(record);
    } else {
      alertsByMediaKey.set(media.key, { media, alerts: [record] });
    }
  }

  const groups = Array.from(alertsByMediaKey.values());
  const concurrency = options.concurrency ?? DEFAULT_CONCURRENCY;

  await runWithConcurrency(groups, concurrency, async ({ media, alerts }) => {
    summary.uniqueTitlesChecked += 1;

    let availability: FlatrateAvailability;
    try {
      availability = await fetchFlatrateAvailability(
        media.type,
        String(media.tmdbId),
        apiKey,
        options.tmdbOptions,
      );
    } catch (error) {
      // Ein Fehler bei einem Titel bricht den Gesamtlauf nicht ab.
      summary.errors += 1;
      logger.error(
        `Fehler bei Titel ${media.tmdbId} (${media.type})`,
        error,
      );
      return;
    }

    if (!availability.available) return;

    for (const alert of alerts) {
      await notifyAlert(alert, availability, summary);
    }
  });

  logger.info("checkAvailability abgeschlossen", summary);
  return summary;
}

export const checkAvailability = onSchedule(
  {
    schedule: "0 9 * * *",
    timeZone: "Europe/Berlin",
  },
  async () => {
    await runCheckAvailability();
  },
);
