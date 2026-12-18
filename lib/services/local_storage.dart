import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Everything saved on the phone (survives closing the app), kept in
/// `shared_preferences`.
class LocalStorage {
  LocalStorage._(this._prefs);

  final SharedPreferences _prefs;

  static const _kUserName = 'user_name';
  static const _kOnboarded = 'onboarded';
  static const _kFavorites = 'favorite_leagues';
  static const _kStandingsLeague = 'standings_league';
  static const _kThemeMode = 'theme_mode';

  static Future<LocalStorage> create() async =>
      LocalStorage._(await SharedPreferences.getInstance());

  String get userName => _prefs.getString(_kUserName) ?? '';
  Future<void> saveUserName(String v) => _prefs.setString(_kUserName, v);

  bool get onboarded => _prefs.getBool(_kOnboarded) ?? false;
  Future<void> saveOnboarded(bool v) => _prefs.setBool(_kOnboarded, v);

  /// League codes (e.g. "PL") the user starred.
  Set<String> get favoriteLeagues =>
      (_prefs.getStringList(_kFavorites) ?? const <String>[]).toSet();
  Future<void> saveFavoriteLeagues(Set<String> v) =>
      _prefs.setStringList(_kFavorites, v.toList());

  String? get standingsLeague => _prefs.getString(_kStandingsLeague);
  Future<void> saveStandingsLeague(String code) =>
      _prefs.setString(_kStandingsLeague, code);

  ThemeMode get themeMode =>
      _prefs.getString(_kThemeMode) == 'light' ? ThemeMode.light : ThemeMode.dark;
  Future<void> saveThemeMode(ThemeMode mode) =>
      _prefs.setString(_kThemeMode, mode == ThemeMode.light ? 'light' : 'dark');
}
