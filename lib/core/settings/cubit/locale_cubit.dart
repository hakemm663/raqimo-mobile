import 'dart:async';
import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../local_settings_store.dart';

/// App-wide locale (en/ar), toggled from the app bar. RTL follows
/// automatically from Flutter's Directionality once the locale is 'ar' —
/// no separate RTL flag needed.
///
/// On first run (no saved locale) the app follows the device locale,
/// defaulting to English when the device locale is neither 'ar' nor 'en'.
class LocaleCubit extends Cubit<Locale> {
  final LocalSettingsStore _store;

  static Locale _initial(LocalSettingsStore store) {
    final String? saved = store.locale;
    if (saved != null) return Locale(saved);
    // First run — mirror the device locale (supports 'ar' and 'en' only).
    final String deviceLang =
        PlatformDispatcher.instance.locale.languageCode;
    return Locale(deviceLang == 'ar' ? 'ar' : 'en');
  }

  LocaleCubit(this._store) : super(_initial(_store));

  void toggle() {
    final Locale next = state.languageCode == 'ar' ? const Locale('en') : const Locale('ar');
    emit(next);
    unawaited(_store.setLocale(next.languageCode));
  }

  void setLocale(Locale locale) {
    emit(locale);
    unawaited(_store.setLocale(locale.languageCode));
  }
}
