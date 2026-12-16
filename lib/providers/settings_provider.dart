import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';

/// Cài đặt lưu bằng shared_preferences (chế độ sáng/tối...). Phụ trách: Hoàng.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs)
    : _themeMode = ThemeMode.values.firstWhere(
        (m) => m.name == _prefs.getString(PrefKeys.themeMode),
        orElse: () => ThemeMode.system,
      );

  final SharedPreferences _prefs;
  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _prefs.setString(PrefKeys.themeMode, mode.name);
  }
}
