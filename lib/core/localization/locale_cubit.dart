import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:injectable/injectable.dart';

@injectable
class LocaleCubit extends Cubit<Locale> {
  final SharedPreferences _prefs;
  static const String _localeKey = 'locale';

  LocaleCubit(this._prefs) : super(_loadLocale(_prefs));

  static Locale _loadLocale(SharedPreferences prefs) {
    final localeCode = prefs.getString(_localeKey) ?? 'en';
    return Locale(localeCode);
  }

  void toggleLocale() {
    final newLocale = state.languageCode == 'en' ? const Locale('ar') : const Locale('en');
    _prefs.setString(_localeKey, newLocale.languageCode);
    emit(newLocale);
  }
}
