export const MAX_SUGGESTIONS = 8;
export const MAX_REASON_LENGTH = 100;
const MAX_TITLE_LENGTH = 200;
const MAX_LABEL_LENGTH = 50;
const MAX_INTERPRETATIONS = 6;

export const INTERPRETATION_KINDS = ["occasion", "person", "genre", "other"] as const;
export type InterpretationKind = (typeof INTERPRETATION_KINDS)[number];

export interface AiInterpretation {
  kind: InterpretationKind;
  label: string;
}

export interface AiSuggestion {
  title: string;
  year: number;
  type: "movie" | "tv";
  reason: string;
}

export interface AiSearchResponse {
  interpretation: AiInterpretation[];
  suggestions: AiSuggestion[];
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

function cleanText(value: unknown, maxLength: number): string | null {
  if (typeof value !== "string") return null;
  const text = value.replace(/\s+/g, " ").trim();
  if (text.length === 0 || text.length > maxLength) return null;
  return text;
}

function truncateReason(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const text = value.replace(/\s+/g, " ").trim();
  if (text.length <= MAX_REASON_LENGTH) return text;
  return `${text.slice(0, MAX_REASON_LENGTH - 1).trimEnd()}…`;
}

function parseInterpretation(raw: unknown): AiInterpretation | null {
  if (!isRecord(raw)) return null;
  const kind = INTERPRETATION_KINDS.find((candidate) => candidate === raw.kind);
  const label = cleanText(raw.label, MAX_LABEL_LENGTH);
  if (kind === undefined || label === null) return null;
  return { kind, label };
}

function parseSuggestion(raw: unknown): AiSuggestion | null {
  if (!isRecord(raw)) return null;
  const title = cleanText(raw.title, MAX_TITLE_LENGTH);
  const reason = truncateReason(raw.reason);
  const { year, type } = raw;
  if (
    title === null ||
    reason === null ||
    typeof year !== "number" ||
    !Number.isInteger(year) ||
    year < 1850 ||
    year > 2100 ||
    (type !== "movie" && type !== "tv")
  ) {
    return null;
  }
  return { title, year, type, reason };
}

/**
 * Prüft die Modellantwort gegen das Schema, verwirft ungültige Einträge und
 * Duplikate, kürzt `reason` und begrenzt auf {@link MAX_SUGGESTIONS}.
 * Liefert `null`, wenn die Antwort kein Objekt mit den beiden Listen ist.
 */
export function parseModelResponse(raw: unknown): AiSearchResponse | null {
  if (!isRecord(raw)) return null;
  if (!Array.isArray(raw.suggestions) || !Array.isArray(raw.interpretation)) return null;

  const interpretation = raw.interpretation
    .map(parseInterpretation)
    .filter((entry): entry is AiInterpretation => entry !== null)
    .slice(0, MAX_INTERPRETATIONS);

  const seen = new Set<string>();
  const suggestions: AiSuggestion[] = [];
  for (const entry of raw.suggestions) {
    const suggestion = parseSuggestion(entry);
    if (suggestion === null) continue;
    const key = `${suggestion.type}|${suggestion.year}|${suggestion.title.toLowerCase()}`;
    if (seen.has(key)) continue;
    seen.add(key);
    suggestions.push(suggestion);
    if (suggestions.length === MAX_SUGGESTIONS) break;
  }
  return { interpretation, suggestions };
}
