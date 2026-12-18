import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_whistle_app/services/local_storage.dart';

class SettingsState {
  const SettingsState({
    required this.userName,
    required this.onboarded,
    required this.favoriteLeagues,
    required this.themeMode,
  });

  final String userName;
  final bool onboarded;
  final Set<String> favoriteLeagues;
  final ThemeMode themeMode;

  SettingsState copyWith({
    String? userName,
    bool? onboarded,
    Set<String>? favoriteLeagues,
    ThemeMode? themeMode,
  }) {
    return SettingsState(
      userName: userName ?? this.userName,
      onboarded: onboarded ?? this.onboarded,
      favoriteLeagues: favoriteLeagues ?? this.favoriteLeagues,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

/// User settings saved on the phone: name, onboarding, favourite leagues
/// and theme.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._storage)
      : super(SettingsState(
          userName: _storage.userName,
          onboarded: _storage.onboarded,
          favoriteLeagues: _storage.favoriteLeagues,
          themeMode: _storage.themeMode,
        ));

  final LocalStorage _storage;

  /// Called by the onboarding form: saves the name (and the leagues picked).
  Future<void> completeOnboarding(String name, Set<String> favorites) async {
    emit(state.copyWith(
      userName: name,
      onboarded: true,
      favoriteLeagues: favorites,
    ));
    await _storage.saveUserName(name);
    await _storage.saveFavoriteLeagues(favorites);
    await _storage.saveOnboarded(true);
  }

  Future<void> toggleFavorite(String leagueCode) async {
    final favorites = Set<String>.of(state.favoriteLeagues);
    if (!favorites.remove(leagueCode)) favorites.add(leagueCode);
    emit(state.copyWith(favoriteLeagues: favorites));
    await _storage.saveFavoriteLeagues(favorites);
  }

  Future<void> toggleTheme() async {
    final mode =
        state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    emit(state.copyWith(themeMode: mode));
    await _storage.saveThemeMode(mode);
  }
}
