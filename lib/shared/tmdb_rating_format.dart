/// Formats a TMDB vote average for display on a 0–100 scale.
String formatTmdbRating(double voteAverage) =>
    (voteAverage * 10).round().toString();
