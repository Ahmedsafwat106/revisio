import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:injectable/injectable.dart';

@injectable
class ThemeCubit extends Cubit<bool> {
  final SharedPreferences _prefs;
  static const String _themeKey = 'isDarkMode';

  ThemeCubit(this._prefs) : super(_prefs.getBool(_themeKey) ?? false);

  void toggleTheme() {
    final newTheme = !state;
    _prefs.setBool(_themeKey, newTheme);
    emit(newTheme);
  }
}
