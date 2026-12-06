import { readFileSync } from "node:fs";
import { resolve } from "node:path";

import { describe, expect, it } from "vitest";

import "../../src/lib/options";
import { aiSearch } from "../../src/ai/aiSearch";
import { parseModelResponse } from "../../src/ai/schema";

// Dieselbe Datei liest der Dart-Test des Repositories
// (test/features/ai_search/data/firebase_ai_search_repository_test.dart).
// Ändert sich das Antwort-Schema, schlägt einer der beiden Tests fehl.
const fixturePath = resolve(__dirname, "../../../test/fixtures/ai_search_response.json");

describe("Vertrag zwischen Function und App", () => {
  it("die Fixture der App ist eine gültige, unveränderte Function-Antwort", () => {
    const fixture: unknown = JSON.parse(readFileSync(fixturePath, "utf8"));
    expect(parseModelResponse(fixture)).toEqual(fixture);
  });

  it("die Callable läuft in europe-west3", () => {
    const endpoint = (aiSearch as unknown as { __endpoint: { region?: string[] } }).__endpoint;
    expect(endpoint.region).toEqual(["europe-west3"]);
  });
});
