type RecordData = Record<string, unknown>;

const movieGenres = new Map([
  ["action", 28], ["abenteuer", 12], ["animation", 16], ["komödie", 35], ["krimi", 80],
  ["dokumentarfilm", 99], ["drama", 18], ["familie", 10751], ["fantasy", 14],
  ["historie", 36], ["horror", 27], ["musik", 10402], ["mystery", 9648],
  ["liebesfilm", 10749], ["science fiction", 878], ["tv-film", 10770],
  ["thriller", 53], ["kriegsfilm", 10752], ["western", 37],
  ["adventure", 12], ["comedy", 35], ["crime", 80], ["documentary", 99], ["family", 10751],
  ["history", 36], ["music", 10402], ["romance", 10749], ["tv movie", 10770], ["war", 10752],
]);
const tvGenres = new Map([
  ["action & adventure", 10759], ["kids", 10762], ["news", 10763], ["reality", 10764],
  ["sci-fi & fantasy", 10765], ["soap", 10766], ["talk", 10767], ["war & politics", 10768],
]);
const pushAlphabet = "-0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ_abcdefghijklmnopqrstuvwxyz";
const epoch = new Date(0);

function record(value: unknown): RecordData | undefined {
  if (typeof value !== "object" || value === null || Array.isArray(value)) return;
  return value as RecordData;
}

function nodes(value: unknown): [string, unknown][] | undefined {
  if (value == null) return [];
  if (Array.isArray(value)) {
    const entries: [string, unknown][] = Object.entries(value as unknown[]);
    return entries.filter(([, entry]) => entry !== null);
  }
  const data = record(value);
  return data && Object.entries(data).sort(([a], [b]) => a < b ? -1 : a === b ? 0 : 1);
}

function text(value: unknown): string | undefined {
  return typeof value === "string" && value.trim() ? value.trim() : undefined;
}

function num(value: unknown): number | undefined {
  if (typeof value !== "number" && (typeof value !== "string" || !/^\d+(\.\d+)?$/.test(value))) return;
  const parsed = Number(value);
  return Number.isFinite(parsed) ? parsed : undefined;
}

function positiveInt(value: unknown): number | null {
  const parsed = num(value);
  return parsed !== undefined && Number.isSafeInteger(parsed) && parsed > 0 ? parsed : null;
}

function media(type: unknown, id: unknown) {
  const tmdbId = positiveInt(id);
  if ((type !== "movie" && type !== "tv") || tmdbId === null) return;
  return { type, tmdbId, key: `${type}_${tmdbId}` };
}

const legacyTimeZone = new Intl.DateTimeFormat("en-US", {
  timeZone: "Europe/Berlin", hourCycle: "h23",
  year: "numeric", month: "numeric", day: "numeric", hour: "numeric", minute: "numeric", second: "numeric",
});

/** Offset of Europe/Berlin from UTC at the given instant, in milliseconds. */
function berlinOffset(millis: number): number {
  const parts = Object.fromEntries(legacyTimeZone.formatToParts(new Date(millis))
    .map(({ type, value }) => [type, Number(value)]));
  const wallClock = Date.UTC(parts.year ?? 0, (parts.month ?? 1) - 1, parts.day ?? 1,
    parts.hour ?? 0, parts.minute ?? 0, parts.second ?? 0);
  return wallClock - (millis - (millis % 1000 + 1000) % 1000);
}

function date(value: unknown): Date | undefined {
  if (typeof value !== "string" || !/^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(\.\d+)?(Z|[+-]\d\d:\d\d)?$/.test(value)) return;
  if (/(Z|[+-]\d\d:\d\d)$/.test(value)) {
    const millis = Date.parse(value);
    return Number.isFinite(millis) ? new Date(millis) : undefined;
  }
  // The legacy app wrote DateTime.now().toIso8601String(): German wall-clock time without offset.
  const wallClock = Date.parse(`${value}Z`);
  if (!Number.isFinite(wallClock)) return;
  const guess = wallClock - berlinOffset(wallClock);
  return new Date(wallClock - berlinOffset(guess));
}

function pushDate(key: string): Date | undefined {
  if (!/^[-\w]{20}$/.test(key)) return;
  let millis = 0;
  for (const char of key.slice(0, 8)) millis = millis * 64 + pushAlphabet.indexOf(char);
  return millis > 0 ? new Date(millis) : undefined;
}

function poster(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const path = value.replace(/^https?:\/\/image\.tmdb\.org\/t\/p\/[^/]+/i, "");
  return /^\/[^/\s?#]+$/.test(path) ? path : null;
}

function isDocId(key: string): boolean {
  return key !== "" && key !== "." && key !== ".." && !key.includes("/")
    && !/^__.*__$/.test(key) && Buffer.byteLength(key) <= 1500;
}

export function mapRtdb(root: unknown) {
  const data = record(root);
  if (!data && root !== null) throw new Error("Invalid RTDB root");
  const userNodes = nodes(data?.users);
  if (!userNodes) throw new Error("Invalid RTDB users node");

  const documents = new Map<string, RecordData>();
  const users: Record<string, ReturnType<typeof mapUser>["counts"]> = Object.create(null) as Record<
    string, ReturnType<typeof mapUser>["counts"]
  >;
  const legacyRootNodes = Object.fromEntries(["junk", "movies", "watchlists"].map(key => [
    key, nodes(data?.[key])?.length ?? 1,
  ]));
  let invalidUsers = 0;
  for (const [uid, value] of userNodes) {
    const user = record(value);
    if (!isDocId(uid) || !user) {
      invalidUsers++;
      continue;
    }
    users[uid] = mapUser(uid, user, documents).counts;
  }
  return { documents, report: { users, legacyRootNodes, invalidUsers } };
}

function mapUser(uid: string, user: RecordData, documents: Map<string, RecordData>) {
  const prefix = `users/${uid}`;
  const counts = {
    library: 0, watchlists: 0, items: 0, alerts: 0, duplicates: 0, invalid: 0,
    ignoredJunk: nodes(user.junk)?.length ?? 1, ignoredGenres: 0, fallbackDates: 0,
  };
  function entries(value: unknown) {
    const result = nodes(value);
    if (!result) counts.invalid++;
    return result ?? [];
  }
  function addedAt(value: unknown, fallback?: Date) {
    const parsed = date(value);
    if (!parsed) counts.fallbackDates++;
    return parsed ?? fallback ?? epoch;
  }

  type LibraryEntry = {
    type: string; tmdbId: number; addedAt: Date; updatedAt: Date; privateRating: number; summary: RecordData;
  };
  const library = new Map<string, LibraryEntry>();
  for (const [id, value] of entries(user.movies)) {
    const row = record(value);
    const ref = media(row?.MediaType, row?.id);
    const title = text(row?.title);
    const privateRating = row?.privateRating == null ? 0 : num(row.privateRating);
    if (!row || !ref || !title || privateRating === undefined || privateRating < 0 || privateRating > 5) {
      counts.invalid++;
      continue;
    }
    const genreIds = new Set<number>();
    for (const [, genre] of entries(row.genre)) {
      const name = text(genre)?.toLowerCase() ?? "";
      const genreId = (ref.type === "tv" ? tvGenres.get(name) : undefined) ?? movieGenres.get(name);
      if (genreId === undefined) counts.ignoredGenres++;
      else genreIds.add(genreId);
    }
    const rating = num(row.rating) ?? 0;
    const timestamp = addedAt(row.addedAt, pushDate(id));
    const existing = library.get(ref.key);
    const summary = {
      title, posterPath: poster(row.image), year: positiveInt(row.year),
      runtimeMinutes: ref.type === "movie" ? positiveInt(row.duration) : null,
      // firestore.rules allows at most 10 genre IDs.
      genreIds: [...genreIds].sort((a, b) => a - b).slice(0, 10), fsk: text(row.fsk) ?? null,
      voteAverage: rating >= 0 && rating <= 100 ? rating / 10 : 0, imdbId: text(row.imdbId) ?? null,
    };
    if (existing) counts.duplicates++;
    library.set(ref.key, {
      type: ref.type, tmdbId: ref.tmdbId,
      privateRating: Math.max(existing?.privateRating ?? 0, privateRating),
      addedAt: existing && existing.addedAt < timestamp ? existing.addedAt : timestamp,
      updatedAt: existing && existing.updatedAt > timestamp ? existing.updatedAt : timestamp,
      summary: existing && existing.updatedAt > timestamp ? existing.summary : summary,
    });
  }
  for (const [key, entry] of library) documents.set(`${prefix}/library/${key}`, entry);
  counts.library = library.size;

  for (const [id, value] of entries(user.watchlists)) {
    const row = record(value);
    const name = text(row?.name);
    if (!row || !isDocId(id) || !name) {
      counts.invalid++;
      continue;
    }
    const path = `${prefix}/watchlists/${id}`;
    const createdAt = addedAt(row.createdAt, pushDate(id));
    documents.set(path, { name, createdAt });
    counts.watchlists++;
    const items = new Map<string, { type: string; tmdbId: number; title: string; posterPath: string | null; addedAt: Date }>();
    for (const [entryId, value] of entries(row.entries)) {
      const entry = record(value);
      const ref = media(entry?.type, entry?.id);
      const title = text(entry?.name);
      if (!entry || !ref || !title) {
        counts.invalid++;
        continue;
      }
      const timestamp = addedAt(entry.addedAt, pushDate(entryId));
      const existing = items.get(ref.key);
      if (existing) counts.duplicates++;
      if (!existing || timestamp < existing.addedAt) {
        items.set(ref.key, { type: ref.type, tmdbId: ref.tmdbId, title, posterPath: poster(entry.image), addedAt: timestamp });
      }
    }
    for (const [key, item] of items) documents.set(`${path}/items/${key}`, item);
    counts.items += items.size;
  }

  const alerts = new Map<string, { type: string; tmdbId: number; title: string; tokens: Set<string>; createdAt: Date }>();
  for (const [token, value] of entries(user.notifications)) {
    for (const [key, payload] of entries(value)) {
      const row = record(payload);
      const match = /^(\d+)_(movie|tv)$/.exec(key);
      const ref = media(match?.[2], match?.[1]);
      const title = text(row?.title) ?? (ref && text(library.get(ref.key)?.summary.title));
      if (!row || !ref || !title || !token || /\s/.test(token)
        || (row.id != null && positiveInt(row.id) !== ref.tmdbId)
        || (row.mediaType != null && row.mediaType !== ref.type)) {
        counts.invalid++;
        continue;
      }
      const createdAt = addedAt(row.addedAt);
      const existing = alerts.get(ref.key);
      if (existing) counts.duplicates++;
      const tokens = existing?.tokens ?? new Set<string>();
      tokens.add(token);
      if (!existing || createdAt < existing.createdAt) {
        alerts.set(ref.key, { type: ref.type, tmdbId: ref.tmdbId, title, tokens, createdAt });
      }
    }
  }
  for (const [key, alert] of alerts) {
    documents.set(`${prefix}/alerts/${key}`, { ...alert, tokens: [...alert.tokens].sort() });
  }
  counts.alerts = alerts.size;
  return { counts };
}
