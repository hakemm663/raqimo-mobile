import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../local_settings_store.dart';

/// App-wide theme mode, toggled from the app bar. Starts from whatever
/// was persisted last session (dark at first).
class ThemeCubit extends Cubit<ThemeMode> {
  final LocalSettingsStore _store;

  ThemeCubit(this._store) : super(_initial(_store));

  static ThemeMode _initial(LocalSettingsStore store) {
    return switch (store.themeMode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      // Raqimo is dark until the person says otherwise.
      _ => ThemeMode.dark,
    };
  }

  void toggle() {
    final ThemeMode next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    emit(next);
    unawaited(_store.setThemeMode(next == ThemeMode.dark ? 'dark' : 'light'));
  }

  void setMode(ThemeMode mode) {
    emit(mode);
    unawaited(_store.setThemeMode(switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    }));
  }
}
