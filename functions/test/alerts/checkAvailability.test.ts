import functionsTest from "firebase-functions-test";
import * as logger from "firebase-functions/logger";
import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";

import * as functions from "../../src";

// vi.mock wird vor die Importe gezogen, deshalb vi.hoisted.
const { mockOnce, mockRef, mockSend } = vi.hoisted(() => {
  const once = vi.fn();
  return { mockOnce: once, mockRef: vi.fn(() => ({ once })), mockSend: vi.fn() };
});

vi.mock("firebase-admin/app", () => ({ initializeApp: vi.fn() }));
vi.mock("firebase-admin/database", () => ({
  getDatabase: () => ({ ref: mockRef }),
}));
vi.mock("firebase-admin/messaging", () => ({
  getMessaging: () => ({ send: mockSend }),
}));
vi.mock("firebase-functions/logger", () => ({
  info: vi.fn(),
  error: vi.fn(),
}));

const testEnv = functionsTest();
const fetchMock = vi.spyOn(globalThis, "fetch");

function givenUsers(users: unknown): void {
  mockOnce.mockResolvedValue({ val: () => users });
}

function providers(...names: string[]): Response {
  return Response.json({
    results: { DE: { flatrate: names.map((name) => ({ provider_name: name })) } },
  });
}

function requestedUrls(): string[] {
  return fetchMock.mock.calls.map(([input]) => (input as URL).href);
}

async function run(): Promise<void> {
  await functions.checkAvailability.run({ scheduleTime: new Date().toISOString() });
}

beforeAll(() => {
  process.env.TMDB_API_KEY = "test-key";
});

beforeEach(() => {
  fetchMock.mockReset();
  mockSend.mockReset().mockResolvedValue("message-id");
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

  it("liest users aus der Realtime Database und benachrichtigt bei Flatrate in DE", async () => {
    givenUsers({
      alice: { notifications: { "token-a": { "268_movie": { title: "Batman" } } } },
    });
    fetchMock.mockResolvedValue(providers("Netflix", "", "WOW"));

    await run();

    expect(mockRef).toHaveBeenCalledWith("users");
    expect(requestedUrls()).toEqual([
      "https://api.themoviedb.org/3/movie/268/watch/providers?api_key=test-key",
    ]);
    expect(mockSend).toHaveBeenCalledWith({
      token: "token-a",
      data: { id: "268", mediaType: "movie", click_action: "FLUTTER_NOTIFICATION_CLICK" },
      notification: {
        title: "Batman jetzt verfügbar!",
        body: "Ab sofort zum Streamen bei Netflix, WOW verfügbar! 🎉",
      },
    });
  });

  it("nutzt den Text ohne Anbieter, wenn TMDB keine Namen liefert", async () => {
    givenUsers({
      alice: { notifications: { "token-a": { "1399_tv": { title: "GoT" } } } },
    });
    fetchMock.mockResolvedValue(providers(""));

    await run();

    expect(mockSend).toHaveBeenCalledWith(
      expect.objectContaining({
        notification: {
          title: "GoT jetzt verfügbar!",
          body: "Ab sofort zum Streamen verfügbar! 🎉",
        },
      }),
    );
  });

  it.each([
    ["ohne Ergebnisse", {}],
    ["nur in einem anderen Land", { results: { US: { flatrate: [{ provider_name: "Hulu" }] } } }],
    ["nur als Leihtitel", { results: { DE: { rent: [{ provider_name: "Apple TV" }] } } }],
  ])("sendet nichts: %s", async (_name, body) => {
    givenUsers({
      alice: { notifications: { "token-a": { "268_movie": { title: "Batman" } } } },
    });
    fetchMock.mockResolvedValue(Response.json(body));

    await run();

    expect(mockSend).not.toHaveBeenCalled();
  });

  it.each([
    ["keine Nutzer", null],
    ["Nutzer ohne Benachrichtigungen", { alice: { movies: {} } }],
  ])("ruft TMDB nicht auf: %s", async (_name, users) => {
    givenUsers(users);

    await run();

    expect(fetchMock).not.toHaveBeenCalled();
    expect(mockSend).not.toHaveBeenCalled();
  });

  it("bricht ohne TMDB_API_KEY ab, bevor RTDB oder TMDB angefragt werden", async () => {
    vi.stubEnv("TMDB_API_KEY", "");
    try {
      givenUsers({
        alice: { notifications: { "token-a": { "268_movie": { title: "Batman" } } } },
      });

      await run();

      expect(logger.error).toHaveBeenCalledWith(
        "TMDB_API_KEY fehlt (functions/.env) – Lauf abgebrochen",
      );
      expect(mockOnce).not.toHaveBeenCalled();
      expect(fetchMock).not.toHaveBeenCalled();
      expect(mockSend).not.toHaveBeenCalled();
    } finally {
      vi.unstubAllEnvs();
    }
  });

  it("macht nach einem TMDB-Fehler weiter und loggt den API-Key nicht", async () => {
    givenUsers({
      alice: {
        notifications: {
          "token-a": { "1_movie": { title: "A" }, "2_movie": { title: "B" } },
        },
      },
    });
    fetchMock
      .mockResolvedValueOnce(new Response("", { status: 429 }))
      .mockResolvedValueOnce(providers("Netflix"));

    await run();

    expect(mockSend).toHaveBeenCalledTimes(1);
    expect(logger.error).toHaveBeenCalledWith(
      "Fehler bei Titel 1 (movie)",
      new Error("TMDB /3/movie/1/watch/providers antwortete mit HTTP 429"),
    );
    expect(JSON.stringify(vi.mocked(logger.error).mock.calls)).not.toContain("test-key");
  });

  it("macht nach einem fehlgeschlagenen Versand beim nächsten Nutzer weiter", async () => {
    givenUsers({
      alice: { notifications: { "token-a": { "268_movie": { title: "Batman" } } } },
      bob: { notifications: { "token-b": { "268_movie": { title: "Batman" } } } },
    });
    fetchMock.mockImplementation(() => Promise.resolve(providers("Netflix")));
    mockSend.mockRejectedValueOnce(new Error("token ungültig"));

    await run();

    expect(mockSend).toHaveBeenCalledTimes(2);
    expect(mockSend).toHaveBeenLastCalledWith(expect.objectContaining({ token: "token-b" }));
  });
});
