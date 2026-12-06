import { describe, expect, it } from "vitest";
import { parseModelResponse } from "../../src/ai/schema";

const valid = { title: "Der Polarexpress", year: 2004, type: "movie", reason: "Hanks spielt mehrere Rollen." };

describe("parseModelResponse", () => {
  it("accepts a valid response", () => {
    const result = parseModelResponse({
      interpretation: [{ kind: "occasion", label: "Weihnachten" }],
      suggestions: [valid],
    });
    expect(result).toEqual({ interpretation: [{ kind: "occasion", label: "Weihnachten" }], suggestions: [valid], people: [] });
  });

  it.each([null, "text", [], 3, {}, { suggestions: [] }, { interpretation: [] }, { interpretation: {}, suggestions: [] }])(
    "rejects non-conforming top level %j", (raw) => {
      expect(parseModelResponse(raw)).toBeNull();
    });

  it("liest Personen, verwirft ungültige und doppelte und begrenzt auf 4", () => {
    const result = parseModelResponse({
      interpretation: [],
      suggestions: [],
      people: [
        { name: "Tom Hanks" },
        { name: "tom hanks" },
        { name: "" },
        { name: 7 },
        "Text",
        { name: "Meg Ryan" },
        { name: "Rita Wilson" },
        { name: "Tim Allen" },
        { name: "Zu viel" },
      ],
    });
    expect(result?.people).toEqual([{ name: "Tom Hanks" }, { name: "Meg Ryan" }, { name: "Rita Wilson" }, { name: "Tim Allen" }]);
  });

  it("behandelt fehlende oder falsch getypte Personenliste als leer", () => {
    expect(parseModelResponse({ interpretation: [], suggestions: [] })?.people).toEqual([]);
    expect(parseModelResponse({ interpretation: [], suggestions: [], people: "Tom" })?.people).toEqual([]);
  });

  it("truncates reason to 100 characters", () => {
    const result = parseModelResponse({ interpretation: [], suggestions: [{ ...valid, reason: "x".repeat(300) }] });
    expect(result?.suggestions[0]?.reason).toHaveLength(100);
  });

  it("keeps a reason of exactly 100 characters untouched", () => {
    const reason = "y".repeat(100);
    expect(parseModelResponse({ interpretation: [], suggestions: [{ ...valid, reason }] })?.suggestions[0]?.reason).toBe(reason);
  });

  it("limits to 8 suggestions", () => {
    const suggestions = Array.from({ length: 12 }, (_, i) => ({ ...valid, title: `Titel ${i}` }));
    expect(parseModelResponse({ interpretation: [], suggestions })?.suggestions).toHaveLength(8);
  });

  it("discards invalid entries and keeps the valid ones", () => {
    const result = parseModelResponse({
      interpretation: [{ kind: "mood", label: "x" }, { kind: "genre", label: "" }, { kind: "genre", label: "Drama" }, 5],
      suggestions: [
        { ...valid, type: "person" },
        { ...valid, year: "2004" },
        { ...valid, year: 2004.5 },
        { ...valid, year: 1500 },
        { ...valid, title: "" },
        { ...valid, title: 7 },
        { ...valid, reason: undefined },
        null,
        "Titel",
        valid,
      ],
    });
    expect(result?.interpretation).toEqual([{ kind: "genre", label: "Drama" }]);
    expect(result?.suggestions).toEqual([valid]);
  });

  it("removes duplicates and drops unknown fields", () => {
    const result = parseModelResponse({
      interpretation: [],
      suggestions: [valid, { ...valid, title: "der polarexpress", id: 5 }, { ...valid, type: "tv" }],
    });
    expect(result?.suggestions).toHaveLength(2);
    expect(Object.keys(result?.suggestions[0] ?? {}).sort()).toEqual(["reason", "title", "type", "year"]);
  });
});
