import { describe, expect, it } from "vitest";

import { DAILY_LIMIT, resolveDailyLimit } from "../../src/ai/usage";

describe("resolveDailyLimit", () => {
  it("nutzt ohne Konfiguration das Standardlimit", () => {
    expect(resolveDailyLimit("u1", {})).toBe(DAILY_LIMIT);
  });

  it("nutzt AI_DAILY_LIMIT für alle", () => {
    expect(resolveDailyLimit("u1", { AI_DAILY_LIMIT: "100" })).toBe(100);
  });

  it("bevorzugt die Ausnahme für den Nutzer, andere behalten das Limit", () => {
    const env = { AI_DAILY_LIMIT: "40", AI_LIMIT_OVERRIDES: "u1=500, u2=75" };
    expect(resolveDailyLimit("u1", env)).toBe(500);
    expect(resolveDailyLimit("u2", env)).toBe(75);
    expect(resolveDailyLimit("u3", env)).toBe(40);
  });

  it("übergeht ungültige Werte, statt sie zu übernehmen", () => {
    expect(resolveDailyLimit("u1", { AI_DAILY_LIMIT: "viel" })).toBe(DAILY_LIMIT);
    expect(resolveDailyLimit("u1", { AI_DAILY_LIMIT: "-5" })).toBe(DAILY_LIMIT);
    expect(resolveDailyLimit("u1", { AI_DAILY_LIMIT: "0" })).toBe(DAILY_LIMIT);
    expect(resolveDailyLimit("u1", { AI_LIMIT_OVERRIDES: "u1=abc" })).toBe(DAILY_LIMIT);
    expect(resolveDailyLimit("u1", { AI_LIMIT_OVERRIDES: "u1" })).toBe(DAILY_LIMIT);
    expect(resolveDailyLimit("u1", { AI_LIMIT_OVERRIDES: "u1=1e9999" })).toBe(DAILY_LIMIT);
  });

  it("verwechselt Nutzer mit ähnlicher Kennung nicht", () => {
    expect(resolveDailyLimit("u1", { AI_LIMIT_OVERRIDES: "u10=500" })).toBe(DAILY_LIMIT);
    expect(resolveDailyLimit("u10", { AI_LIMIT_OVERRIDES: "u1=500" })).toBe(DAILY_LIMIT);
  });
});
