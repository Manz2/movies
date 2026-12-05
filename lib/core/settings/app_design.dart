/// Wählbare Designs der App (ADR-0022). Die Farben dazu stehen in
/// `app/theme.dart`; gespeichert wird der Name des Werts.
enum AppDesign {
  /// Folgt dem System: hell [matinee], dunkel [lateShow].
  system,

  /// „Matinee“: Petrol und Koralle, hell.
  matinee,

  /// „Spätvorstellung“: Petrol und Koralle, dunkel.
  lateShow,

  /// „Samtsaal“: Pflaumenrot und Messing, nur dunkel.
  velvet,

  /// „Abspann“: Schwarz und Weiß, nur dunkel.
  credits,
}
