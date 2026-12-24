"""Erzeugt assets/data/oscar_wins.json und oscar_awards.json aus dem Datensatz.

oscar_wins.json: {"<imdbId>": <Anzahl gewonnener Oscars>}, nur Titel mit mindestens
einem Gewinn. Gezählt wird wie in der bisherigen SQLite-Abfrage der App
(`FilmId LIKE '%tt…%' AND Winner = 1`): eine Gewinner-Zeile zählt einmal für
jeden Film, den sie in `FilmId` nennt (mehrere sind durch `|` getrennt).

oscar_awards.json: Details zu den Gewinnen für die Antippen-Ansicht, ohne
wissenschaftlich-technische Preise:
{"c": [<Kategorie auf Deutsch>],
 "f": {"<imdbId>": [[<Kategorie-Index>, "<Name(n)>"], ...]},
 "p": {"<imdbId der Person, nm…>": [[<Kategorie-Index>, "<Filmtitel>"], ...]}}

Eingabe ist die tab-getrennte oscars/oscars.csv (nicht eingecheckt), z. B. aus
https://github.com/DLu/oscar_data (BSD-2-Clause, siehe LICENSE_OSCAR_DATA).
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
NAME_ID = re.compile(r"nm\d+")

# Deutsche Bezeichnungen; Unbekanntes bleibt als englischer Titel erhalten.
CATEGORIES_DE = {
    "BEST PICTURE": "Bester Film",
    "ACTOR IN A LEADING ROLE": "Beste Hauptrolle (männlich)",
    "ACTRESS IN A LEADING ROLE": "Beste Hauptrolle (weiblich)",
    "ACTOR IN A SUPPORTING ROLE": "Beste Nebenrolle (männlich)",
    "ACTRESS IN A SUPPORTING ROLE": "Beste Nebenrolle (weiblich)",
    "DIRECTING": "Beste Regie",
    "DIRECTING (Comedy Picture)": "Beste Regie (Komödie)",
    "DIRECTING (Dramatic Picture)": "Beste Regie (Drama)",
    "WRITING (Original Screenplay)": "Bestes Originaldrehbuch",
    "WRITING (Adapted Screenplay)": "Bestes adaptiertes Drehbuch",
    "WRITING (Original Story)": "Beste Originalgeschichte",
    "CINEMATOGRAPHY": "Beste Kamera",
    "CINEMATOGRAPHY (Black-and-White)": "Beste Kamera (Schwarzweiß)",
    "CINEMATOGRAPHY (Color)": "Beste Kamera (Farbe)",
    "FILM EDITING": "Bester Schnitt",
    "ART DIRECTION": "Bestes Szenenbild",
    "ART DIRECTION (Black-and-White)": "Bestes Szenenbild (Schwarzweiß)",
    "ART DIRECTION (Color)": "Bestes Szenenbild (Farbe)",
    "COSTUME DESIGN": "Bestes Kostümdesign",
    "COSTUME DESIGN (Black-and-White)": "Bestes Kostümdesign (Schwarzweiß)",
    "COSTUME DESIGN (Color)": "Bestes Kostümdesign (Farbe)",
    "MAKEUP AND HAIRSTYLING": "Bestes Make-up und beste Frisuren",
    "MUSIC (Original Score)": "Beste Filmmusik",
    "MUSIC (Original Song)": "Bester Filmsong",
    "MUSIC (Original Song Score or Adaptation Score)": "Beste Musikbearbeitung",
    "SOUND MIXING": "Bester Ton (Mischung)",
    "SOUND EDITING": "Bester Tonschnitt",
    "SOUND RECORDING": "Beste Tonaufnahme",
    "SOUND": "Bester Ton",
    "VISUAL EFFECTS": "Beste visuelle Effekte",
    "SPECIAL ACHIEVEMENT AWARD (Visual Effects)": "Sonderpreis für visuelle Effekte",
    "SPECIAL ACHIEVEMENT AWARD (Sound Effects Editing)": "Sonderpreis für Tonschnitt",
    "SPECIAL ACHIEVEMENT AWARD": "Sonderpreis",
    "ANIMATED FEATURE FILM": "Bester Animationsfilm",
    "INTERNATIONAL FEATURE FILM": "Bester internationaler Film",
    "SPECIAL FOREIGN LANGUAGE FILM AWARD": "Sonderpreis für fremdsprachigen Film",
    "DOCUMENTARY (Feature)": "Bester Dokumentarfilm",
    "DOCUMENTARY (Short Subject)": "Bester Dokumentar-Kurzfilm",
    "SHORT FILM (Animated)": "Bester animierter Kurzfilm",
    "SHORT FILM (Live Action)": "Bester Kurzfilm",
    "SHORT SUBJECT (One-reel)": "Bester Kurzfilm (eine Rolle)",
    "SHORT SUBJECT (Two-reel)": "Bester Kurzfilm (zwei Rollen)",
    "SHORT SUBJECT (Comedy)": "Bester Kurzfilm (Komödie)",
    "SHORT SUBJECT (Novelty)": "Bester Kurzfilm (Novelty)",
    "SHORT SUBJECT (Color)": "Bester Kurzfilm (Farbe)",
    "UNIQUE AND ARTISTIC PICTURE": "Einzigartige und künstlerische Produktion",
    "WRITING (Title Writing)": "Beste Zwischentitel",
    "ASSISTANT DIRECTOR": "Regieassistenz",
    "DANCE DIRECTION": "Tanzregie",
    "HONORARY AWARD": "Ehrenoscar",
    "SPECIAL AWARD": "Sonderpreis",
    "IRVING G. THALBERG MEMORIAL AWARD": "Irving-G.-Thalberg-Gedenkpreis",
    "JEAN HERSHOLT HUMANITARIAN AWARD": "Jean-Hersholt-Preis für humanitäres Engagement",
    "GORDON E. SAWYER AWARD": "Gordon-E.-Sawyer-Preis",
    "JOHN A. BONNER MEDAL OF COMMENDATION": "John-A.-Bonner-Medaille",
    "MEDAL OF COMMENDATION": "Anerkennungsmedaille",
    "AWARD OF COMMENDATION": "Anerkennungspreis",
}


def count_wins(rows):
    wins = Counter()
    for row in rows:
        if not is_win(row):
            continue
        wins.update(set(IMDB_ID.findall(row["FilmId"] or "")))
    return wins


def is_win(row):
    return (row["Winner"] or "").strip().lower() == "true"


def build_awards(rows):
    """Details der Gewinne, ohne wissenschaftlich-technische Preise."""
    categories, index = [], {}
    films, people = {}, {}
    for row in rows:
        if not is_win(row) or row["Class"] == "SciTech":
            continue
        canonical = (row["CanonicalCategory"] or "").strip()
        label = CATEGORIES_DE.get(canonical) or canonical.title()
        if label not in index:
            index[label] = len(categories)
            categories.append(label)
        category = index[label]
        names = (row["Name"] or "").strip()
        for film_id in dict.fromkeys(IMDB_ID.findall(row["FilmId"] or "")):
            entry = [category, names]
            if entry not in films.setdefault(film_id, []):
                films[film_id].append(entry)
        titles = " / ".join(t for t in (row["Film"] or "").split("|") if t)
        for person_id in dict.fromkeys(NAME_ID.findall(row["NomineeIds"] or "")):
            entry = [category, titles]
            if entry not in people.setdefault(person_id, []):
                people[person_id].append(entry)
    return {"c": categories, "f": dict(sorted(films.items())), "p": dict(sorted(people.items()))}


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--csv", type=Path, default=ROOT / "oscars" / "oscars.csv")
    parser.add_argument(
        "--out", type=Path, default=ROOT / "assets" / "data" / "oscar_wins.json"
    )
    parser.add_argument(
        "--awards-out",
        type=Path,
        default=ROOT / "assets" / "data" / "oscar_awards.json",
    )
    args = parser.parse_args()

    if not args.csv.is_file():
        sys.exit(f"Eingabedatei nicht gefunden: {args.csv}")

    with args.csv.open(encoding="utf-8-sig", newline="") as source:
        rows = list(csv.DictReader(source, delimiter="\t"))
    wins = count_wins(rows)

    if not wins:
        sys.exit("Keine Gewinner gefunden – Format der Eingabedatei prüfen.")

    with args.out.open("w", encoding="utf-8", newline="\n") as target:
        json.dump(dict(sorted(wins.items())), target, separators=(",", ":"))
        target.write("\n")

    with args.awards_out.open("w", encoding="utf-8", newline="\n") as target:
        json.dump(build_awards(rows), target, ensure_ascii=False, separators=(",", ":"))
        target.write("\n")

    print(f"{args.out}: {len(wins)} Titel, {sum(wins.values())} Gewinne")


if __name__ == "__main__":
    main()
