import { getFirestore, type Firestore } from "firebase-admin/firestore";
import * as logger from "firebase-functions/logger";
import { HttpsError, onCall, type CallableRequest } from "firebase-functions/v2/https";

import { AiConfigError, createVertexModel, type AiModel } from "./model";
import { parseModelResponse, type AiSearchResponse } from "./schema";
import { consumeDailyQuota, resolveDailyLimit } from "./usage";

export const MAX_QUERY_LENGTH = 200;
export const MODEL_TIMEOUT_MS = 25_000;

export interface AiSearchDeps {
  createModel: () => AiModel;
  firestore: () => Firestore;
  now: () => Date;
  timeoutMs: number;
  /** Tageslimit des Nutzers (Standard, Umgebungsvariablen). */
  dailyLimit: (uid: string) => number;
}

const defaultDeps: AiSearchDeps = {
  createModel: () => createVertexModel(),
  firestore: () => getFirestore(),
  now: () => new Date(),
  timeoutMs: MODEL_TIMEOUT_MS,
  dailyLimit: (uid) => resolveDailyLimit(uid),
};

function readQuery(data: unknown): string {
  const query = (data as { query?: unknown } | null)?.query;
  if (typeof query !== "string") {
    throw new HttpsError("invalid-argument", "query muss ein Text sein");
  }
  const trimmed = query.trim();
  if (trimmed.length === 0 || trimmed.length > MAX_QUERY_LENGTH) {
    throw new HttpsError("invalid-argument", `query braucht 1 bis ${MAX_QUERY_LENGTH} Zeichen`);
  }
  return trimmed;
}

class AiTimeoutError extends Error {}

async function askModel(model: AiModel, query: string, timeoutMs: number): Promise<unknown> {
  const controller = new AbortController();
  let timer: NodeJS.Timeout | undefined;
  const timeout = new Promise<never>((_, reject) => {
    timer = setTimeout(() => {
      controller.abort();
      reject(new AiTimeoutError());
    }, timeoutMs);
  });
  try {
    return await Promise.race([model.suggest(query, controller.signal), timeout]);
  } finally {
    clearTimeout(timer);
  }
}

/**
 * Fachlogik der Callable. Loggt nur Fehlerart und Dauer, nie Suchtext oder UID.
 */
export async function handleAiSearch(
  request: Pick<CallableRequest<unknown>, "auth" | "data">,
  deps: AiSearchDeps = defaultDeps,
): Promise<AiSearchResponse> {
  const uid = request.auth?.uid;
  if (uid === undefined) {
    throw new HttpsError("unauthenticated", "Anmeldung erforderlich");
  }
  const query = readQuery(request.data);
  const started = Date.now();

  let model: AiModel;
  try {
    model = deps.createModel();
  } catch (error) {
    if (error instanceof AiConfigError) {
      logger.error("aiSearch: Konfiguration fehlt", { kind: "config" });
      throw new HttpsError("internal", error.message);
    }
    throw error;
  }

  await consumeDailyQuota(deps.firestore(), uid, deps.now(), deps.dailyLimit(uid));

  let raw: unknown;
  try {
    raw = await askModel(model, query, deps.timeoutMs);
  } catch (error) {
    const timedOut = error instanceof AiTimeoutError;
    logger.error("aiSearch: Modellaufruf fehlgeschlagen", {
      kind: timedOut ? "timeout" : "model",
      durationMs: Date.now() - started,
    });
    throw timedOut
      ? new HttpsError("deadline-exceeded", "Die KI hat nicht rechtzeitig geantwortet")
      : new HttpsError("unavailable", "Die KI-Suche ist gerade nicht verfügbar");
  }

  const result = parseModelResponse(raw);
  if (result === null) {
    logger.error("aiSearch: Antwort entspricht nicht dem Schema", {
      kind: "schema",
      durationMs: Date.now() - started,
    });
    throw new HttpsError("internal", "Ungültige Antwort der KI");
  }
  logger.info("aiSearch: ok", { durationMs: Date.now() - started, suggestions: result.suggestions.length });
  return result;
}

export const aiSearch = onCall({ timeoutSeconds: 30 }, (request) => handleAiSearch(request));
