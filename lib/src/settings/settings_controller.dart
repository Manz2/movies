import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:json_store/json_store.dart';
import 'package:logger/logger.dart';
import 'package:movies/src/db_service_firebase.dart';
import 'package:movies/src/home/movie.dart';
import 'package:movies/src/login/login_view.dart';
import 'package:movies/src/tmdb_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_service.dart';

class SettingsController with ChangeNotifier {
  final String? uid;
  SettingsController(this._settingsService, {required this.uid});

  final SettingsService _settingsService;
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;
  Logger logger = Logger();

  Future<void> loadSettings() async {
    _themeMode = await _settingsService.themeMode();

    notifyListeners();
  }

  Future<void> updateThemeMode(ThemeMode? newThemeMode) async {
    if (newThemeMode == null) return;
    if (newThemeMode == _themeMode) return;
    _themeMode = newThemeMode;
    notifyListeners();
    await _settingsService.updateThemeMode(newThemeMode);
  }

  Future<void> syncMovies() async {
    DbServiceFirebase dbServiceFirebase = DbServiceFirebase(uid!);
    TmdbService tmdbService = TmdbService();
    List<Movie> movies = await dbServiceFirebase.getMovies();
    for (Movie movie in movies) {
      try {
        Movie movie2 = await tmdbService.getMovieWithCredits(movie);
        await dbServiceFirebase.setMovie(movie2);
      } on Exception catch (e) {
        logger.e('Fehler beim Synchronisieren der Filme: $e');
      }
    }
    logger.i('Filme synchronisiert');
  }

  Future<void> clearDataBase() async {
    final jsonStore = JsonStore(dbName: 'movies');
    jsonStore.clearDataBase();
  }

  Future<void> saveFontSize(double fontSize) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('font_size', fontSize);
  }

  Future<List<Movie>> removeDublicates() async {
    DbServiceFirebase dbServiceFirebase = DbServiceFirebase(uid!);
    return await dbServiceFirebase.removeDuplicates();
  }

  void logout(BuildContext context) async {
    final jsonStore = JsonStore(dbName: 'movies');
    jsonStore.clearDataBase();
    final prefs = SharedPreferences.getInstance();
    prefs.then((value) => value.clear());
    FirebaseAuth.instance.signOut();
    Navigator.pushNamedAndRemoveUntil(
      context,
      LoginView.routeName,
      (route) => false,
    );
  }

  Future<String?> deleteAccount(BuildContext context) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        return 'Kein eingeloggter Nutzer gefunden.';
      }

      await user.delete();

      final jsonStore = JsonStore(dbName: 'movies');
      await jsonStore.clearDataBase();
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      if (!context.mounted) return null;
      Navigator.pushNamedAndRemoveUntil(
        context,
        LoginView.routeName,
        (route) => false,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        return 'Bitte melde dich erneut an, bevor du den Account löschst.';
      }
      return e.message ?? 'Account konnte nicht gelöscht werden.';
    } catch (_) {
      return 'Account konnte nicht gelöscht werden.';
    }
  }

  Future<void> removeNotifications() async {
    DbServiceFirebase dbServiceFirebase = DbServiceFirebase(uid!);
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    // Altbestand: Umstieg auf register()/onRegistered erst mit Phase 3 (Alerts).
    // ignore: deprecated_member_use
    String? token = await messaging.getToken();
    await dbServiceFirebase.removeAllNotifications(token!);
  }
}
