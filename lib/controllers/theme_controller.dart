import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  ThemeController(this._storage) {
    final savedTheme = _storage.getInt('themeMode');
    if (savedTheme != null) {
      _themeMode = ThemeMode.values[savedTheme];
    }
  }

  static late final ThemeController to;

  final SharedPreferences _storage;
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    _storage.setInt('themeMode', mode.index);
    notifyListeners();
  }
}
