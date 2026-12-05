"""Erzeugt assets/data/oscar_wins.json aus dem Oscar-Datensatz.

Ergebnis: {"<imdbId>": <Anzahl gewonnener Oscars>}, nur Titel mit mindestens
einem Gewinn. Gezählt wird wie in der bisherigen SQLite-Abfrage der App
(`FilmId LIKE '%tt…%' AND Winner = 1`): eine Gewinner-Zeile zählt einmal für
jeden Film, den sie in `FilmId` nennt (mehrere sind durch `|` getrennt).

Eingabe ist die tab-getrennte oscars/oscars.csv (nicht eingecheckt).
Nur Standardbibliothek, Aufruf aus dem Repo-Wurzelverzeichnis:

    python oscars/build_oscar_wins.py [--csv PFAD] [--out PFAD]
"""

import argparse
import csv
import json
import re
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
IMDB_ID = re.compile(r"tt\d+")


def count_wins(rows):
    wins = Counter()
    for row in rows:
        if (row["Winner"] or "").strip().lower() != "true":
            continue
        wins.update(set(IMDB_ID.findall(row["FilmId"] or "")))
    return wins


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--csv", type=Path, default=ROOT / "oscars" / "oscars.csv")
    parser.add_argument(
        "--out", type=Path, default=ROOT / "assets" / "data" / "oscar_wins.json"
    )
    args = parser.parse_args()

    if not args.csv.is_file():
        sys.exit(f"Eingabedatei nicht gefunden: {args.csv}")

    with args.csv.open(encoding="utf-8-sig", newline="") as source:
        wins = count_wins(csv.DictReader(source, delimiter="\t"))

    if not wins:
        sys.exit("Keine Gewinner gefunden – Format der Eingabedatei prüfen.")

    with args.out.open("w", encoding="utf-8", newline="\n") as target:
        json.dump(dict(sorted(wins.items())), target, separators=(",", ":"))
        target.write("\n")

    print(f"{args.out}: {len(wins)} Titel, {sum(wins.values())} Gewinne")


if __name__ == "__main__":
    main()
