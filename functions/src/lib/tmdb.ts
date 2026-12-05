interface WatchProvidersResponse {
  results?: {
    DE?: {
      flatrate?: { provider_name?: string }[];
    };
  };
}

/** Flatrate-Anbieter eines Titels in Deutschland (Quelle: JustWatch via TMDB). */
export interface FlatrateAvailability {
  available: boolean;
  providerNames: string[];
}

export interface TmdbRequestOptions {
  /** Maximale Anzahl Versuche insgesamt (inkl. Erstversuch). Standard: 3. */
  maxAttempts?: number;
  /** Basis-Wartezeit für exponentiellen Backoff in ms. Standard: 500. */
  baseDelayMs?: number;
  /** Maximale Wartezeit pro Retry in ms. Standard: 10_000. */
  maxDelayMs?: number;
  /** Injizierbare Sleep-Funktion (für Tests ohne echte Wartezeit). */
  sleep?: (ms: number) => Promise<void>;
  /** Injizierbare Zufallsquelle in [0, 1) für Jitter. */
  random?: () => number;
}

const DEFAULT_MAX_ATTEMPTS = 3;
const DEFAULT_BASE_DELAY_MS = 500;
const DEFAULT_MAX_DELAY_MS = 10_000;

function defaultSleep(ms: number): Promise<void> {
  return new Promise((resolve) => {
    setTimeout(resolve, ms);
  });
}

function sanitizeMessage(message: string, apiKey: string): string {
  if (!apiKey) return message;
  return message.split(apiKey).join("[redacted]");
}

function parseRetryAfterMs(headerValue: string | null): number | null {
  if (headerValue === null) return null;
  const trimmed = headerValue.trim();
  if (!/^\d+$/.test(trimmed)) return null;
  const seconds = Number(trimmed);
  if (!Number.isSafeInteger(seconds) || seconds < 0) return null;
  return seconds * 1000;
}

function computeBackoffMs(
  response: Response,
  attempt: number,
  baseDelayMs: number,
  maxDelayMs: number,
  random: () => number,
): number {
  const retryAfterMs = parseRetryAfterMs(response.headers.get("retry-after"));
  if (retryAfterMs !== null) {
    return Math.min(retryAfterMs, maxDelayMs);
  }

  const exponential = baseDelayMs * 2 ** (attempt - 1);
  const maxJitter = Math.floor(baseDelayMs / 2) + 1;
  const jitter = Math.floor(random() * maxJitter);
  return Math.min(exponential + jitter, maxDelayMs);
}

/**
 * Fragt die deutschen Flatrate-Streaming-Anbieter (JustWatch via TMDB) ab.
 * Behandelt HTTP 429 mit `Retry-After` (Sekunden) bzw. exponentiellem Backoff
 * mit Jitter. Fehlermeldungen enthalten niemals den API-Key.
 */
export async function fetchFlatrateAvailability(
  mediaType: string,
  id: string,
  apiKey: string,
  options: TmdbRequestOptions = {},
): Promise<FlatrateAvailability> {
  const maxAttempts = Math.max(1, options.maxAttempts ?? DEFAULT_MAX_ATTEMPTS);
  const baseDelayMs = options.baseDelayMs ?? DEFAULT_BASE_DELAY_MS;
  const maxDelayMs = options.maxDelayMs ?? DEFAULT_MAX_DELAY_MS;
  const sleep = options.sleep ?? defaultSleep;
  const random = options.random ?? Math.random;

  const path = `/3/${mediaType}/${id}/watch/providers`;
  const url = new URL(path, "https://api.themoviedb.org");
  url.searchParams.set("api_key", apiKey);

  for (let attempt = 1; attempt <= maxAttempts; attempt += 1) {
    let response: Response | undefined;
    let fetchError: Error | undefined;
    try {
      response = await fetch(url);
    } catch (error) {
      const reason =
        error instanceof Error
          ? sanitizeMessage(error.message, apiKey)
          : "Netzwerkfehler";
      // Nur den Pfad nennen: die vollständige URL enthält den API-Key.
      // Original-Error bewusst nicht als `cause` anhängen (kann API-Key enthalten).
      fetchError = new Error(`TMDB ${path} fehlgeschlagen: ${reason}`);
    }
    if (fetchError !== undefined || response === undefined) {
      throw fetchError ?? new Error(`TMDB ${path} fehlgeschlagen: Netzwerkfehler`);
    }

    if (response.status === 429 && attempt < maxAttempts) {
      const delayMs = computeBackoffMs(
        response,
        attempt,
        baseDelayMs,
        maxDelayMs,
        random,
      );
      await sleep(delayMs);
      continue;
    }

    if (!response.ok) {
      // Nur den Pfad nennen: die vollständige URL enthält den API-Key.
      throw new Error(`TMDB ${path} antwortete mit HTTP ${response.status}`);
    }

    const body = (await response.json()) as WatchProvidersResponse;
    const flatrate = body.results?.DE?.flatrate ?? [];

    return {
      available: flatrate.length > 0,
      providerNames: flatrate
        .map((provider) => provider.provider_name)
        .filter((name): name is string => Boolean(name)),
    };
  }

  throw new Error(`TMDB ${path} antwortete mit HTTP 429`);
}
