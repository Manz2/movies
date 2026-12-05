interface WatchProvidersResponse {
  results?: {
    DE?: {
      flatrate?: { provider_name?: string }[];
    };
  };
}

/** Flatrate-Anbieter eines Titels in Deutschland (Quelle: JustWatch via TMDB). */
export interface FlatrateAvailability {
  available: boolean;
  providerNames: string[];
}

export async function fetchFlatrateAvailability(
  mediaType: string,
  id: string,
  apiKey: string,
): Promise<FlatrateAvailability> {
  const path = `/3/${mediaType}/${id}/watch/providers`;
  const url = new URL(path, "https://api.themoviedb.org");
  url.searchParams.set("api_key", apiKey);

  const response = await fetch(url);
  if (!response.ok) {
    // Nur den Pfad nennen: die vollständige URL enthält den API-Key.
    throw new Error(`TMDB ${path} antwortete mit HTTP ${response.status}`);
  }

  const body = (await response.json()) as WatchProvidersResponse;
  const flatrate = body.results?.DE?.flatrate ?? [];

  return {
    available: flatrate.length > 0,
    providerNames: flatrate
      .map((provider) => provider.provider_name)
      .filter((name): name is string => Boolean(name)),
  };
}
