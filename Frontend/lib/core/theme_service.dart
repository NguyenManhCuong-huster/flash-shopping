import 'package:flutter/material.dart';

import 'settings_store.dart';

/// Quản lý chế độ giao diện (sáng/tối).
/// - Đọc/lưu ưu tiên từ [SettingsStore].
/// - Không còn hỗ trợ chế độ 'system'.
class ThemeService extends ChangeNotifier {
  ThemeService(this._settings);

  final SettingsStore _settings;

  /// Chế độ hiện tại đang được áp dụng (light / dark).
  ThemeMode get mode => _settings.themeMode;

  /// Thay đổi chế độ giao diện và lưu ngay vào SharedPreferences.
  Future<void> setMode(ThemeMode mode) async {
    await _settings.setThemeMode(mode);
    notifyListeners();
  }

  /// Trả về nhãn hiển thị cho từng chế độ.
  String label(ThemeMode m) => switch (m) {
        ThemeMode.light => 'Sáng',
        ThemeMode.dark => 'Tối',
        ThemeMode.system => 'Sáng', // fallback
      };
}
