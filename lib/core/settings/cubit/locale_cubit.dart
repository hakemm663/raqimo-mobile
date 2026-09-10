import 'dart:async';
import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../local_settings_store.dart';

/// App-wide locale (en/ar), toggled from the app bar. RTL follows
/// automatically from Flutter's Directionality once the locale is 'ar' —
/// no separate RTL flag needed.
class LocaleCubit extends Cubit<Locale> {
  final LocalSettingsStore _store;

  LocaleCubit(this._store) : super(Locale(_store.locale ?? 'en'));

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
