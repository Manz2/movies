import functionsTest from "firebase-functions-test";
import * as logger from "firebase-functions/logger";
import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";

import * as functions from "../../src";
import {
  runCheckAvailability,
  runWithConcurrency,
} from "../../src/alerts/checkAvailability";

// vi.mock wird vor die Importe gezogen, deshalb vi.hoisted.
const {
  mockCollectionGroup,
  mockGet,
  mockSendEach,
  mockArrayRemove,
} = vi.hoisted(() => {
  const get = vi.fn();
  const collectionGroup = vi.fn(() => ({ get }));
  const sendEach = vi.fn();
  const arrayRemove = vi.fn((...elements: unknown[]) => ({
    __op: "arrayRemove",
    elements,
  }));
  return {
    mockCollectionGroup: collectionGroup,
    mockGet: get,
    mockSendEach: sendEach,
    mockArrayRemove: arrayRemove,
  };
});

vi.mock("firebase-admin/app", () => ({ initializeApp: vi.fn() }));
vi.mock("firebase-admin/firestore", () => ({
  getFirestore: () => ({ collectionGroup: mockCollectionGroup }),
  FieldValue: { arrayRemove: mockArrayRemove },
}));
vi.mock("firebase-admin/messaging", () => ({
  getMessaging: () => ({ sendEach: mockSendEach }),
}));
vi.mock("firebase-functions/logger", () => ({
  info: vi.fn(),
  error: vi.fn(),
}));

interface MockAlertDoc {
  id: string;
  data: () => Record<string, unknown>;
  ref: {
    delete: ReturnType<typeof vi.fn<() => Promise<void>>>;
    update: ReturnType<typeof vi.fn<(data: Record<string, unknown>) => Promise<void>>>;
  };
}

const testEnv = functionsTest();
const fetchMock = vi.spyOn(globalThis, "fetch");
const noSleep = vi.fn<(ms: number) => Promise<void>>().mockResolvedValue(undefined);

function createAlertDoc(
  id: string,
  fields: Record<string, unknown>,
): MockAlertDoc {
  return {
    id,
    data: () => fields,
    ref: {
      delete: vi.fn<() => Promise<void>>().mockResolvedValue(undefined),
      update: vi
        .fn<(data: Record<string, unknown>) => Promise<void>>()
        .mockResolvedValue(undefined),
    },
  };
}

function givenAlerts(docs: MockAlertDoc[]): void {
  mockGet.mockResolvedValue({ docs });
}

function providers(...names: string[]): Response {
  return Response.json({
    results: { DE: { flatrate: names.map((name) => ({ provider_name: name })) } },
  });
}

function multicastSuccess(count: number): {
  responses: { success: boolean; messageId: string }[];
  successCount: number;
  failureCount: number;
} {
  return {
    responses: Array.from({ length: count }, (_, idx) => ({
      success: true,
      messageId: `msg-${idx}`,
    })),
    successCount: count,
    failureCount: 0,
  };
}

function requestedUrls(): string[] {
  return fetchMock.mock.calls.map(([input]) => (input as URL).href);
}

beforeAll(() => {
  process.env.TMDB_API_KEY = "test-secret-api-key";
});

beforeEach(() => {
  fetchMock.mockReset();
  noSleep.mockClear();
  mockCollectionGroup.mockClear();
  mockGet.mockReset().mockResolvedValue({ docs: [] });
  mockArrayRemove.mockClear();
  mockSendEach.mockReset().mockImplementation(
    (messages: unknown[]) => Promise.resolve(multicastSuccess(messages.length)),
  );
});

afterAll(() => {
  testEnv.cleanup();
});

describe("checkAvailability", () => {
  it("läuft täglich um 09:00 Europe/Berlin in europe-west3", () => {
    const endpoint = functions.checkAvailability.__endpoint;

    expect(endpoint.region).toEqual(["europe-west3"]);
    expect(endpoint.scheduleTrigger).toMatchObject({
      schedule: "0 9 * * *",
      timeZone: "Europe/Berlin",
    });
  });

  it("bricht ohne TMDB_API_KEY ab, bevor Firestore oder TMDB angefragt werden", async () => {
    vi.stubEnv("TMDB_API_KEY", "");
    try {
      givenAlerts([
        createAlertDoc("movie_268", {
          type: "movie",
          tmdbId: 268,
          title: "Batman",
          tokens: ["fcm-token-alpha-1234567890"],
        }),
      ]);

      await functions.checkAvailability.run({
        scheduleTime: new Date().toISOString(),
      });

      expect(logger.error).toHaveBeenCalledWith(
        "TMDB_API_KEY fehlt (functions/.env) – Lauf abgebrochen",
      );
      expect(mockCollectionGroup).not.toHaveBeenCalled();
      expect(fetchMock).not.toHaveBeenCalled();
      expect(mockSendEach).not.toHaveBeenCalled();
    } finally {
      vi.unstubAllEnvs();
    }
  });

  it("dedupliziert über mehrere Nutzer, sendet JustWatch-Text + { type, id } und löscht erledigte Alerts", async () => {
    const aliceAlert = createAlertDoc("movie_268", {
      type: "movie",
      tmdbId: 268,
      title: "Batman",
      tokens: ["token-alice-1-abcdefghij", "token-alice-2-abcdefghij"],
    });
    const bobAlert = createAlertDoc("movie_268", {
      type: "movie",
      tmdbId: 268,
      title: "Batman",
      tokens: ["token-bob-1-abcdefghijkl"],
    });
    givenAlerts([aliceAlert, bobAlert]);
    fetchMock.mockResolvedValueOnce(providers("Netflix", "", "WOW"));

    const summary = await runCheckAvailability({
      tmdbOptions: { sleep: noSleep },
    });

    expect(mockCollectionGroup).toHaveBeenCalledWith("alerts");
    expect(requestedUrls()).toEqual([
      "https://api.themoviedb.org/3/movie/268/watch/providers?api_key=test-secret-api-key",
    ]);

    expect(mockSendEach).toHaveBeenCalledTimes(2);
    expect(mockSendEach).toHaveBeenNthCalledWith(1, [
      {
        token: "token-alice-1-abcdefghij",
        data: { type: "movie", id: "268" },
        notification: {
          title: "Batman jetzt verfügbar!",
          body: "Ab sofort zum Streamen bei Netflix, WOW verfügbar! (Daten: JustWatch)",
        },
      },
      {
        token: "token-alice-2-abcdefghij",
        data: { type: "movie", id: "268" },
        notification: {
          title: "Batman jetzt verfügbar!",
          body: "Ab sofort zum Streamen bei Netflix, WOW verfügbar! (Daten: JustWatch)",
        },
      },
    ]);
    expect(mockSendEach).toHaveBeenNthCalledWith(2, [
      {
        token: "token-bob-1-abcdefghijkl",
        data: { type: "movie", id: "268" },
        notification: {
          title: "Batman jetzt verfügbar!",
          body: "Ab sofort zum Streamen bei Netflix, WOW verfügbar! (Daten: JustWatch)",
        },
      },
    ]);

    expect(aliceAlert.ref.delete).toHaveBeenCalledTimes(1);
    expect(bobAlert.ref.delete).toHaveBeenCalledTimes(1);
    expect(summary).toEqual({
      uniqueTitlesChecked: 1,
      alertsChecked: 2,
      sentPushes: 3,
      theatricalPushes: 0,
      removedInvalidTokens: 0,
      deletedAlerts: 2,
      cleanedEmptyAlerts: 0,
      errors: 0,
    });
    expect(logger.info).toHaveBeenCalledWith(
      "checkAvailability abgeschlossen",
      summary,
    );
  });

  it("nutzt JustWatch-Attribution auch ohne Anbieternamen und parst MediaRef aus der Doc-ID als Fallback", async () => {
    const alert = createAlertDoc("tv_1399", {
      title: "Game of Thrones",
      tokens: ["token-series-1234567890"],
    });
    givenAlerts([alert]);
    fetchMock.mockResolvedValueOnce(providers(""));

    await runCheckAvailability({ tmdbOptions: { sleep: noSleep } });

    expect(requestedUrls()).toEqual([
      "https://api.themoviedb.org/3/tv/1399/watch/providers?api_key=test-secret-api-key",
    ]);
    expect(mockSendEach).toHaveBeenCalledWith([
      {
        token: "token-series-1234567890",
        data: { type: "tv", id: "1399" },
        notification: {
          title: "Game of Thrones jetzt verfügbar!",
          body: "Ab sofort zum Streamen verfügbar! (Daten: JustWatch)",
        },
      },
    ]);
    expect(alert.ref.delete).toHaveBeenCalledTimes(1);
  });

  it("überspringt und bereinigt Alerts mit leerem tokens-Array ohne TMDB-Aufruf", async () => {
    const emptyAlert = createAlertDoc("movie_268", {
      type: "movie",
      tmdbId: 268,
      title: "Batman",
      tokens: [],
    });
    const whitespaceOnlyAlert = createAlertDoc("tv_42", {
      type: "tv",
      tmdbId: 42,
      title: "Serie",
      tokens: ["   "],
    });
    givenAlerts([emptyAlert, whitespaceOnlyAlert]);

    const summary = await runCheckAvailability({
      tmdbOptions: { sleep: noSleep },
    });

    expect(fetchMock).not.toHaveBeenCalled();
    expect(mockSendEach).not.toHaveBeenCalled();
    expect(emptyAlert.ref.delete).toHaveBeenCalledTimes(1);
    expect(whitespaceOnlyAlert.ref.delete).toHaveBeenCalledTimes(1);
    expect(summary).toEqual({
      uniqueTitlesChecked: 0,
      alertsChecked: 0,
      sentPushes: 0,
      theatricalPushes: 0,
      removedInvalidTokens: 0,
      deletedAlerts: 0,
      cleanedEmptyAlerts: 2,
      errors: 0,
    });
  });

  it.each([
    ["ohne Ergebnisse", {}],
    ["nur in einem anderen Land", { results: { US: { flatrate: [{ provider_name: "Hulu" }] } } }],
    ["nur als Leihtitel", { results: { DE: { rent: [{ provider_name: "Apple TV" }] } } }],
  ])("sendet nichts und behält den Alert: %s", async (_label, body) => {
    const alert = createAlertDoc("movie_268", {
      type: "movie",
      tmdbId: 268,
      title: "Batman",
      tokens: ["token-alice-1234567890"],
    });
    givenAlerts([alert]);
    fetchMock.mockResolvedValueOnce(Response.json(body));
    fetchMock.mockResolvedValueOnce(Response.json({ results: [] }));

    const summary = await runCheckAvailability({
      tmdbOptions: { sleep: noSleep },
    });

    expect(mockSendEach).not.toHaveBeenCalled();
    expect(alert.ref.delete).not.toHaveBeenCalled();
    expect(alert.ref.update).not.toHaveBeenCalled();
    expect(summary).toMatchObject({
      uniqueTitlesChecked: 1,
      alertsChecked: 1,
      sentPushes: 0,
      theatricalPushes: 0,
      deletedAlerts: 0,
      errors: 0,
    });
  });

  describe("Kinostart in Deutschland", () => {
    const createdAt = (iso: string): { toDate: () => Date } => ({
      toDate: () => new Date(iso),
    });
    const releaseDates = (type: number, day: string): Response =>
      Response.json({
        results: [
          {
            iso_3166_1: "DE",
            release_dates: [{ type, release_date: `${day}T00:00:00.000Z` }],
          },
          {
            iso_3166_1: "US",
            release_dates: [{ type: 3, release_date: "2020-01-01T00:00:00.000Z" }],
          },
        ],
      });

    beforeEach(() => {
      vi.useFakeTimers({ toFake: ["Date"] });
      vi.setSystemTime(new Date("2027-01-14T08:00:00Z"));
    });

    afterEach(() => {
      vi.useRealTimers();
    });

    function givenUnavailableMovie(created: string): MockAlertDoc {
      const alert = createAlertDoc("movie_1", {
        type: "movie",
        tmdbId: 1,
        title: "Neuer Film",
        tokens: ["token-alice-1234567890"],
        createdAt: createdAt(created),
      });
      givenAlerts([alert]);
      fetchMock.mockResolvedValueOnce(Response.json({}));
      return alert;
    }

    it("meldet den Kinostart am Starttag und behält den Alert", async () => {
      const alert = givenUnavailableMovie("2026-12-20T10:00:00Z");
      fetchMock.mockResolvedValueOnce(releaseDates(3, "2027-01-14"));
      mockSendEach.mockResolvedValueOnce(multicastSuccess(1));

      const summary = await runCheckAvailability({ tmdbOptions: { sleep: noSleep } });

      expect(requestedUrls()[1]).toContain("/3/movie/1/release_dates");
      expect(mockSendEach).toHaveBeenCalledTimes(1);
      const [messages] = mockSendEach.mock.calls[0] as [
        { notification: { title: string } }[],
      ];
      expect(messages[0]?.notification.title).toBe("Neuer Film startet heute im Kino!");
      expect(alert.ref.delete).not.toHaveBeenCalled();
      expect(summary).toMatchObject({ theatricalPushes: 1, sentPushes: 0, deletedAlerts: 0 });
    });

    it.each([
      ["Start liegt noch in der Zukunft", "2027-01-20", "2026-12-20T10:00:00Z"],
      ["Start war gestern", "2027-01-13", "2026-12-20T10:00:00Z"],
      ["Alert erst am Starttag angelegt", "2027-01-14", "2027-01-14T06:00:00Z"],
    ])("sendet nichts: %s", async (_label, day, created) => {
      givenUnavailableMovie(created);
      fetchMock.mockResolvedValueOnce(releaseDates(3, day));

      const summary = await runCheckAvailability({ tmdbOptions: { sleep: noSleep } });

      expect(mockSendEach).not.toHaveBeenCalled();
      expect(summary).toMatchObject({ theatricalPushes: 0, errors: 0 });
    });

    it("zählt einen Fehler beim Abruf, ohne den Lauf abzubrechen", async () => {
      givenUnavailableMovie("2026-12-20T10:00:00Z");
      fetchMock.mockResolvedValueOnce(new Response("", { status: 500 }));

      const summary = await runCheckAvailability({ tmdbOptions: { sleep: noSleep } });

      expect(mockSendEach).not.toHaveBeenCalled();
      expect(summary).toMatchObject({ theatricalPushes: 0, errors: 1 });
    });
  });

  it("begrenzt parallele TMDB-Anfragen über den Promise-Pool", async () => {
    const docs = Array.from({ length: 12 }, (_, idx) =>
      createAlertDoc(`tv_${idx + 1}`, {
        type: "tv",
        tmdbId: idx + 1,
        title: `Serie ${idx + 1}`,
        tokens: [`token-${idx + 1}-1234567890`],
      }),
    );
    givenAlerts(docs);

    let inFlight = 0;
    let maxInFlight = 0;
    fetchMock.mockImplementation(async () => {
      inFlight += 1;
      maxInFlight = Math.max(maxInFlight, inFlight);
      await new Promise((resolve) => {
        setTimeout(resolve, 10);
      });
      inFlight -= 1;
      return Response.json({});
    });

    const summary = await runCheckAvailability({
      concurrency: 4,
      tmdbOptions: { sleep: noSleep },
    });

    expect(maxInFlight).toBe(4);
    expect(fetchMock).toHaveBeenCalledTimes(12);
    expect(summary?.uniqueTitlesChecked).toBe(12);
  });

  it("wiederholt 429 mit Retry-After und macht nach Backoff-Abbruch beim nächsten Titel weiter ohne API-Key zu loggen", async () => {
    const alertRetrySuccess = createAlertDoc("movie_1", {
      type: "movie",
      tmdbId: 1,
      title: "Film Eins",
      tokens: ["token-user-1-1234567890"],
    });
    const alertExhausted = createAlertDoc("movie_2", {
      type: "movie",
      tmdbId: 2,
      title: "Film Zwei",
      tokens: ["token-user-2-1234567890"],
    });
    const alertHealthy = createAlertDoc("movie_3", {
      type: "movie",
      tmdbId: 3,
      title: "Film Drei",
      tokens: ["token-user-3-1234567890"],
    });
    givenAlerts([alertRetrySuccess, alertExhausted, alertHealthy]);

    let movie1Calls = 0;
    fetchMock.mockImplementation((input) => {
      const href = (input as URL).href;
      if (href.includes("/movie/1/")) {
        movie1Calls += 1;
        if (movie1Calls === 1) {
          return Promise.resolve(
            new Response("", { status: 429, headers: { "Retry-After": "2" } }),
          );
        }
        return Promise.resolve(providers("Netflix"));
      }
      if (href.includes("/movie/2/")) {
        return Promise.resolve(new Response("", { status: 429 }));
      }
      return Promise.resolve(providers("Prime Video"));
    });

    const summary = await runCheckAvailability({
      concurrency: 1,
      tmdbOptions: {
        maxAttempts: 3,
        baseDelayMs: 500,
        sleep: noSleep,
        random: () => 0,
      },
    });

    expect(noSleep.mock.calls).toEqual([[2000], [500], [1000]]);
    expect(alertRetrySuccess.ref.delete).toHaveBeenCalledTimes(1);
    expect(alertExhausted.ref.delete).not.toHaveBeenCalled();
    expect(alertHealthy.ref.delete).toHaveBeenCalledTimes(1);
    expect(summary).toEqual({
      uniqueTitlesChecked: 3,
      alertsChecked: 3,
      sentPushes: 2,
      theatricalPushes: 0,
      removedInvalidTokens: 0,
      deletedAlerts: 2,
      cleanedEmptyAlerts: 0,
      errors: 1,
    });

    const allLogCalls = JSON.stringify([
      ...vi.mocked(logger.info).mock.calls,
      ...vi.mocked(logger.error).mock.calls,
    ]);
    expect(allLogCalls).not.toContain("test-secret-api-key");
  });

  it("entfernt ungültige Tokens aus tokens und behält den Alert bei vorübergehendem Fehler der übrigen Tokens", async () => {
    const deadToken1 = "dead-token-one-1234567890";
    const deadToken2 = "dead-token-two-1234567890";
    const transientToken = "live-token-three-1234567890";
    const alert = createAlertDoc("movie_268", {
      type: "movie",
      tmdbId: 268,
      title: "Batman",
      tokens: [deadToken1, deadToken2, transientToken],
    });
    givenAlerts([alert]);
    fetchMock.mockResolvedValueOnce(providers("Netflix"));
    mockSendEach.mockResolvedValueOnce({
      responses: [
        {
          success: false,
          error: {
            code: "messaging/registration-token-not-registered",
            message: "Requested entity was not found.",
          },
        },
        {
          success: false,
          error: {
            code: "messaging/invalid-registration-token",
            message: "Invalid registration token.",
          },
        },
        {
          success: false,
          error: {
            code: "messaging/internal-error",
            message: "Temporary FCM error",
          },
        },
      ],
      successCount: 0,
      failureCount: 3,
    });

    const summary = await runCheckAvailability({
      tmdbOptions: { sleep: noSleep },
    });

    expect(alert.ref.delete).not.toHaveBeenCalled();
    expect(mockArrayRemove).toHaveBeenCalledWith(deadToken1, deadToken2);
    expect(alert.ref.update).toHaveBeenCalledWith({
      tokens: {
        __op: "arrayRemove",
        elements: [deadToken1, deadToken2],
      },
    });
    expect(summary).toEqual({
      uniqueTitlesChecked: 1,
      alertsChecked: 1,
      sentPushes: 0,
      theatricalPushes: 0,
      removedInvalidTokens: 2,
      deletedAlerts: 0,
      cleanedEmptyAlerts: 0,
      errors: 1,
    });

    const allLogs = JSON.stringify([
      ...vi.mocked(logger.info).mock.calls,
      ...vi.mocked(logger.error).mock.calls,
    ]);
    expect(allLogs).not.toContain(deadToken1);
    expect(allLogs).not.toContain(deadToken2);
    expect(allLogs).not.toContain(transientToken);
  });

  it("löscht den Alert bei mindestens einem erfolgreichen Push auch wenn ein weiteres Token ungültig ist", async () => {
    const validToken = "valid-token-one-1234567890";
    const deadToken = "dead-token-two-1234567890";
    const alert = createAlertDoc("movie_268", {
      type: "movie",
      tmdbId: 268,
      title: "Batman",
      tokens: [validToken, deadToken],
    });
    givenAlerts([alert]);
    fetchMock.mockResolvedValueOnce(providers("Netflix"));
    mockSendEach.mockResolvedValueOnce({
      responses: [
        { success: true, messageId: "msg-1" },
        {
          success: false,
          error: {
            code: "messaging/registration-token-not-registered",
            message: "Not registered",
          },
        },
      ],
      successCount: 1,
      failureCount: 1,
    });

    const summary = await runCheckAvailability({
      tmdbOptions: { sleep: noSleep },
    });

    expect(alert.ref.delete).toHaveBeenCalledTimes(1);
    expect(alert.ref.update).not.toHaveBeenCalled();
    expect(summary).toEqual({
      uniqueTitlesChecked: 1,
      alertsChecked: 1,
      sentPushes: 1,
      theatricalPushes: 0,
      removedInvalidTokens: 1,
      deletedAlerts: 1,
      cleanedEmptyAlerts: 0,
      errors: 0,
    });
  });

  it("behält den Alert bei komplett fehlgeschlagenem FCM-Multicast und macht mit dem nächsten Nutzer weiter", async () => {
    const aliceAlert = createAlertDoc("movie_268", {
      type: "movie",
      tmdbId: 268,
      title: "Batman",
      tokens: ["token-alice-short"],
    });
    const bobAlert = createAlertDoc("movie_268", {
      type: "movie",
      tmdbId: 268,
      title: "Batman",
      tokens: ["token-bob-1234567890"],
    });
    givenAlerts([aliceAlert, bobAlert]);
    fetchMock.mockResolvedValueOnce(providers("Netflix"));
    mockSendEach
      .mockRejectedValueOnce(new Error("FCM unavailable"))
      .mockResolvedValueOnce(multicastSuccess(1));

    const summary = await runCheckAvailability({
      tmdbOptions: { sleep: noSleep },
    });

    expect(aliceAlert.ref.delete).not.toHaveBeenCalled();
    expect(bobAlert.ref.delete).toHaveBeenCalledTimes(1);
    expect(summary).toEqual({
      uniqueTitlesChecked: 1,
      alertsChecked: 2,
      sentPushes: 1,
      theatricalPushes: 0,
      removedInvalidTokens: 0,
      deletedAlerts: 1,
      cleanedEmptyAlerts: 0,
      errors: 1,
    });
  });
});

describe("runWithConcurrency", () => {
  it("verarbeitet alle Einträge ohne das Parallelitätslimit zu überschreiten", async () => {
    const items = [1, 2, 3, 4, 5, 6];
    const seen: number[] = [];
    let active = 0;
    let peak = 0;

    await runWithConcurrency(items, 2, async (item) => {
      active += 1;
      peak = Math.max(peak, active);
      await Promise.resolve();
      seen.push(item);
      active -= 1;
    });

    expect(peak).toBe(2);
    expect(seen.sort((a, b) => a - b)).toEqual(items);
  });
});
