import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/domain/person.dart';

part 'person_filmography.freezed.dart';

/// Filmografie-Eintrag mit abgeleitetem Bibliotheksstatus des aktuellen Nutzers.
@freezed
abstract class PersonFilmographyItem with _$PersonFilmographyItem {
  const factory PersonFilmographyItem({
    required PersonFilmographyEntry credit,
    required bool inLibrary,
  }) = _PersonFilmographyItem;
}

/// Gleicht [credits] ohne Mutation mit [libraryRefs] ab und sortiert Titel aus
/// der eigenen Bibliothek stabil vor alle übrigen.
List<PersonFilmographyItem> buildPersonFilmography(
  List<PersonFilmographyEntry> credits,
  Set<MediaRef> libraryRefs,
) {
  final inLibrary = <PersonFilmographyItem>[];
  final others = <PersonFilmographyItem>[];
  for (final credit in credits) {
    final contained = libraryRefs.contains(credit.ref);
    final item = PersonFilmographyItem(credit: credit, inLibrary: contained);
    if (contained) {
      inLibrary.add(item);
    } else {
      others.add(item);
    }
  }
  return [...inLibrary, ...others];
}

/// Berechnet das Alter in vollendeten Jahren zwischen [birthday] und
/// [referenceDate]. Liefert `null`, wenn [referenceDate] vor [birthday] liegt.
int? calculateAge(DateTime birthday, DateTime referenceDate) {
  final birthDate = DateTime.utc(birthday.year, birthday.month, birthday.day);
  final refDate = DateTime.utc(
    referenceDate.year,
    referenceDate.month,
    referenceDate.day,
  );
  if (refDate.isBefore(birthDate)) return null;
  var age = refDate.year - birthDate.year;
  final hadBirthdayThisYear =
      refDate.month > birthDate.month ||
      (refDate.month == birthDate.month && refDate.day >= birthDate.day);
  if (!hadBirthdayThisYear) {
    age -= 1;
  }
  return age;
}
