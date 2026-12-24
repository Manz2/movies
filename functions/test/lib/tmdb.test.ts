import { afterAll, beforeEach, describe, expect, it, vi } from "vitest";

import {
  fetchFlatrateAvailability,
  fetchGermanTheatricalRelease,
} from "../../src/lib/tmdb";

const fetchMock = vi.spyOn(globalThis, "fetch");

function providers(...names: string[]): Response {
  return Response.json({
    results: { DE: { flatrate: names.map((name) => ({ provider_name: name })) } },
  });
}

afterAll(() => {
  fetchMock.mockRestore();
});

describe("fetchFlatrateAvailability", () => {
  beforeEach(() => {
    fetchMock.mockReset();
  });

  it("liefert deutsche Flatrate-Anbieter und filtert leere Namen heraus", async () => {
    fetchMock.mockResolvedValueOnce(providers("Netflix", "", "Disney Plus"));

    const result = await fetchFlatrateAvailability("movie", "268", "secret-key");

    expect(result).toEqual({
      available: true,
      providerNames: ["Netflix", "Disney Plus"],
    });
    expect(fetchMock).toHaveBeenCalledTimes(1);
    const requestedUrl = fetchMock.mock.calls[0]?.[0] as URL;
    expect(requestedUrl.href).toBe(
      "https://api.themoviedb.org/3/movie/268/watch/providers?api_key=secret-key",
    );
  });

  it.each([
    ["ohne Ergebnisse", {}],
    ["nur in einem anderen Land", { results: { US: { flatrate: [{ provider_name: "Hulu" }] } } }],
    ["nur als Leihtitel", { results: { DE: { rent: [{ provider_name: "Apple TV" }] } } }],
  ])("meldet nicht verfügbar: %s", async (_label, body) => {
    fetchMock.mockResolvedValueOnce(Response.json(body));

    const result = await fetchFlatrateAvailability("tv", "1399", "secret-key");

    expect(result).toEqual({ available: false, providerNames: [] });
  });

  it("respektiert Retry-After in Sekunden bei HTTP 429 und liefert nach Erfolg", async () => {
    const sleep = vi.fn<(ms: number) => Promise<void>>().mockResolvedValue(undefined);
    fetchMock
      .mockResolvedValueOnce(
        new Response("", { status: 429, headers: { "Retry-After": "3" } }),
      )
      .mockResolvedValueOnce(providers("WOW"));

    const result = await fetchFlatrateAvailability("movie", "268", "secret-key", {
      sleep,
    });

    expect(result).toEqual({ available: true, providerNames: ["WOW"] });
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(sleep).toHaveBeenCalledExactlyOnceWith(3000);
  });

  it("begrenzt Retry-After auf maxDelayMs", async () => {
    const sleep = vi.fn<(ms: number) => Promise<void>>().mockResolvedValue(undefined);
    fetchMock
      .mockResolvedValueOnce(
        new Response("", { status: 429, headers: { "Retry-After": "60" } }),
      )
      .mockResolvedValueOnce(providers("Netflix"));

    await fetchFlatrateAvailability("movie", "268", "secret-key", {
      sleep,
      maxDelayMs: 10_000,
    });

    expect(sleep).toHaveBeenCalledExactlyOnceWith(10_000);
  });

  it("nutzt exponentiellen Backoff mit Jitter bei 429 ohne Retry-After und bricht nach maxAttempts ab", async () => {
    const sleep = vi.fn<(ms: number) => Promise<void>>().mockResolvedValue(undefined);
    const random = vi.fn<() => number>().mockReturnValue(0.5);
    fetchMock.mockImplementation(() =>
      Promise.resolve(new Response("", { status: 429 })),
    );

    await expect(
      fetchFlatrateAvailability("movie", "268", "secret-key", {
        maxAttempts: 3,
        baseDelayMs: 500,
        maxDelayMs: 10_000,
        sleep,
        random,
      }),
    ).rejects.toThrow("TMDB /3/movie/268/watch/providers antwortete mit HTTP 429");

    expect(fetchMock).toHaveBeenCalledTimes(3);
    // Attempt 1: 500 + floor(0.5 * 251) = 625; Attempt 2: 1000 + 125 = 1125
    expect(sleep.mock.calls).toEqual([[625], [1125]]);
  });

  it("wiederholt bei anderen HTTP-Fehlern nicht und leakt den API-Key nicht", async () => {
    const sleep = vi.fn<(ms: number) => Promise<void>>().mockResolvedValue(undefined);
    fetchMock.mockResolvedValueOnce(new Response("", { status: 500 }));

    let caughtError: unknown;
    try {
      await fetchFlatrateAvailability("movie", "268", "super-secret-key", { sleep });
    } catch (error) {
      caughtError = error;
    }

    expect(caughtError).toBeInstanceOf(Error);
    expect((caughtError as Error).message).toBe(
      "TMDB /3/movie/268/watch/providers antwortete mit HTTP 500",
    );
    expect((caughtError as Error).message).not.toContain("super-secret-key");
    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(sleep).not.toHaveBeenCalled();
  });

  it("entfernt den API-Key aus Netzwerkfehlermeldungen", async () => {
    fetchMock.mockRejectedValueOnce(
      new Error(
        "connect ETIMEDOUT https://api.themoviedb.org/3/movie/268/watch/providers?api_key=super-secret-key",
      ),
    );

    let caughtError: unknown;
    try {
      await fetchFlatrateAvailability("movie", "268", "super-secret-key");
    } catch (error) {
      caughtError = error;
    }

    expect(caughtError).toBeInstanceOf(Error);
    expect((caughtError as Error).message).toContain("[redacted]");
    expect((caughtError as Error).message).not.toContain("super-secret-key");
  });
});

describe("fetchGermanTheatricalRelease", () => {
  beforeEach(() => {
    fetchMock.mockReset();
  });

  it("nimmt den frühesten deutschen Kinotermin (Typ 2 oder 3)", async () => {
    fetchMock.mockResolvedValueOnce(
      Response.json({
        results: [
          {
            iso_3166_1: "DE",
            release_dates: [
              { type: 4, release_date: "2026-01-01T00:00:00.000Z" },
              { type: 3, release_date: "2027-01-14T00:00:00.000Z" },
              { type: 2, release_date: "2027-01-10T00:00:00.000Z" },
            ],
          },
          {
            iso_3166_1: "US",
            release_dates: [{ type: 3, release_date: "2026-12-01T00:00:00.000Z" }],
          },
        ],
      }),
    );

    await expect(fetchGermanTheatricalRelease("1", "key")).resolves.toBe("2027-01-10");
  });

  it("liefert null ohne deutschen Kinotermin", async () => {
    fetchMock.mockResolvedValueOnce(Response.json({ results: [] }));

    await expect(fetchGermanTheatricalRelease("1", "key")).resolves.toBeNull();
  });
});
