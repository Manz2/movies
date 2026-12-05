import { describe, expect, it } from "vitest";
import { mapRtdb } from "../../scripts/rtdb-mapping";

describe("RTDB mapping", () => {
  it("maps legacy percent, poster path and genre names to the slim movie summary", () => {
    const { documents, report } = mapRtdb({ users: { tester: { movies: { first: {
      id: "268", MediaType: "movie", title: "Test", privateRating: 3.5,
      image: "https://image.tmdb.org/t/p/w500/test.jpg", rating: "72", duration: 123,
      genre: { 0: "Krimi", 1: "Unbekannt", 3: "Science Fiction" },
      addedAt: "2023-02-01T10:00:00.000", description: "old content", actors: [],
    } } } } });
    expect(documents.get("users/tester/library/movie_268")).toEqual({
      type: "movie", tmdbId: 268, privateRating: 3.5,
      addedAt: new Date("2023-02-01T10:00:00Z"), updatedAt: new Date("2023-02-01T10:00:00Z"),
      summary: { title: "Test", posterPath: "/test.jpg", year: null, runtimeMinutes: 123,
        genreIds: [80, 878], fsk: null, voteAverage: 7.2, imdbId: null },
    });
    expect(report.users.tester?.ignoredGenres).toBe(1);
  });

  it("merges duplicates by rating, time and media type regardless of input order", () => {
    const first = { id: 8, MediaType: "tv", title: "Old", privateRating: 5, addedAt: "2022-01-01T10:00:00Z" };
    const newer = { ...first, title: "New", privateRating: 2, duration: 4, addedAt: "2023-01-01T10:00:00Z" };
    const film = { ...first, MediaType: "movie" };
    const map = (movies: unknown) => mapRtdb({ users: { tester: { movies } } });
    const { documents, report } = map({ y: newer, x: first, z: film });
    expect(documents).toEqual(map({ x: first, z: film, y: newer }).documents);
    expect(documents.get("users/tester/library/tv_8")).toMatchObject({
      privateRating: 5, addedAt: new Date(first.addedAt), updatedAt: new Date(newer.addedAt),
      summary: { title: "New", runtimeMinutes: null },
    });
    expect(documents.has("users/tester/library/movie_8")).toBe(true);
    expect(report.users.tester?.duplicates).toBe(1);
  });

  it("uses the watchlist path key, supports sparse arrays, and omits invalid records", () => {
    const { documents, report } = mapRtdb({ users: { tester: {
      movies: [null, { MediaType: "movie", id: 7, title: "Bad rating", privateRating: 8 }],
      watchlists: { "-NjEtLV-------------": { id: "ignored", name: "To watch", entries: [
        null, { type: "tv", id: "7", name: "Show", image: "/cover.jpg" }, { id: "7", type: "invalid" },
      ] } },
      notifications: { token: {
        "7_tv": { title: "Show" }, "9_movie": { title: "Conflicting ID", id: "12" },
      } },
    } }, junk: { a: 1 }, movies: [null, {}], watchlists: "legacy" });
    const list = "users/tester/watchlists/-NjEtLV-------------";
    expect(documents.get(list)?.createdAt).toEqual(new Date("2023-11-14T22:13:20.000Z"));
    expect(documents.get(`${list}/items/tv_7`)).toEqual({
      type: "tv", tmdbId: 7, title: "Show", posterPath: "/cover.jpg", addedAt: new Date(0),
    });
    expect(documents.get("users/tester/alerts/tv_7")).toMatchObject({ tokens: ["token"], createdAt: new Date(0) });
    expect(documents.size).toBe(3);
    expect(report.users.tester?.invalid).toBe(3);
    expect(report.legacyRootNodes).toEqual({ junk: 1, movies: 1, watchlists: 1 });
  });

  it("rejects malformed source roots and supports a completely empty database", () => {
    expect(() => mapRtdb({ users: true })).toThrow("Invalid RTDB users node");
    expect(() => mapRtdb([])).toThrow("Invalid RTDB root");
    expect(mapRtdb(null).documents.size).toBe(0);
  });
});
