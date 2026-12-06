import { describe, expect, it } from "vitest";

import { AiConfigError, createVertexModel, resolveProject, resolveThinkingLevel } from "../../src/ai/model";

describe("resolveProject", () => {
  it("nimmt GOOGLE_CLOUD_PROJECT vor GCLOUD_PROJECT", () => {
    expect(resolveProject({ GOOGLE_CLOUD_PROJECT: "a", GCLOUD_PROJECT: "b" })).toBe("a");
  });

  it("fällt auf GCLOUD_PROJECT und dann auf FIREBASE_CONFIG zurück", () => {
    expect(resolveProject({ GCLOUD_PROJECT: "b" })).toBe("b");
    expect(resolveProject({ FIREBASE_CONFIG: '{"projectId":"c"}' })).toBe("c");
  });

  it("liefert nichts ohne Angabe oder bei kaputtem FIREBASE_CONFIG", () => {
    expect(resolveProject({})).toBeUndefined();
    expect(resolveProject({ FIREBASE_CONFIG: "kaputt" })).toBeUndefined();
  });
});

describe("createVertexModel", () => {
  it("meldet eine fehlende Modell-ID als Konfigurationsfehler", () => {
    expect(() => createVertexModel({ GCLOUD_PROJECT: "p" })).toThrow(AiConfigError);
  });

  it("meldet eine fehlende Projekt-ID als Konfigurationsfehler statt als SDK-Fehler", () => {
    expect(() => createVertexModel({ AI_MODEL: "m" })).toThrow(AiConfigError);
  });

  it("baut mit Modell und Projekt ohne Fehler", () => {
    expect(() => createVertexModel({ AI_MODEL: "m", GCLOUD_PROJECT: "p" })).not.toThrow();
  });
});

describe("resolveThinkingLevel", () => {
  it("ist optional", () => {
    expect(resolveThinkingLevel({})).toBeUndefined();
    expect(resolveThinkingLevel({ AI_THINKING_LEVEL: " " })).toBeUndefined();
  });

  it("kennt die Stufen unabhängig von der Schreibweise", () => {
    expect(resolveThinkingLevel({ AI_THINKING_LEVEL: "minimal" })).toBe("MINIMAL");
    expect(resolveThinkingLevel({ AI_THINKING_LEVEL: "LOW" })).toBe("LOW");
  });

  it("meldet unbekannte Stufen als Konfigurationsfehler", () => {
    expect(() => resolveThinkingLevel({ AI_THINKING_LEVEL: "viel" })).toThrow(AiConfigError);
  });
});
