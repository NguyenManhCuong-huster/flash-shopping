import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_theme_colors.dart';

/// Helper lấy màu theo Brightness hiện tại của BuildContext.
extension ThemeColorX on BuildContext {
  Color t(AppThemeColor color) => color.resolve(this);
}

/// NFR01: nền trắng, chữ đen, phông Inter 16pt, văn bản căn trái; màu và biểu tượng đồng bộ.
class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppThemeColors.primary.light,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppThemeColors.primary.light,
      surface: AppThemeColors.background.light,
      onSurface: AppThemeColors.text.light,
      error: AppThemeColors.danger.light,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      fontFamily: 'Inter',
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppThemeColors.background.light,
      textTheme: base.textTheme
          .apply(bodyColor: AppThemeColors.text.light, displayColor: AppThemeColors.text.light)
          .copyWith(
            bodyMedium: TextStyle(
              fontSize: 16,
              color: AppThemeColors.text.light,
              fontFamily: 'Inter',
            ),
            bodyLarge: TextStyle(
              fontSize: 18,
              color: AppThemeColors.text.light,
              fontFamily: 'Inter',
            ),
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppThemeColors.background.light,
        foregroundColor: AppThemeColors.text.light,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppThemeColors.surface.light,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppThemeColors.slateBorder.light),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        isDense: true,
        filled: true,
        fillColor: AppThemeColors.inputFill.light,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppThemeColors.background.light,
        indicatorColor: AppThemeColors.primary.light.withValues(alpha: 0.15),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppThemeColors.primary.dark,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppThemeColors.primary.dark,
      surface: AppThemeColors.background.dark,
      onSurface: AppThemeColors.text.dark,
      error: AppThemeColors.danger.dark,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      fontFamily: 'Inter',
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppThemeColors.background.dark,
      textTheme: base.textTheme
          .apply(bodyColor: AppThemeColors.text.dark, displayColor: AppThemeColors.text.dark)
          .copyWith(
            bodyMedium: TextStyle(
              fontSize: 16,
              color: AppThemeColors.text.dark,
              fontFamily: 'Inter',
            ),
            bodyLarge: TextStyle(
              fontSize: 18,
              color: AppThemeColors.text.dark,
              fontFamily: 'Inter',
            ),
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppThemeColors.background.dark,
        foregroundColor: AppThemeColors.text.dark,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppThemeColors.surface.dark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppThemeColors.slateBorder.dark),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        isDense: true,
        filled: true,
        fillColor: AppThemeColors.inputFill.dark,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppThemeColors.background.dark,
        indicatorColor: AppThemeColors.primary.dark.withValues(alpha: 0.15),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// Màu theo trạng thái hạn dùng.
Color statusBackgroundColor(String status) => switch (status) {
  'expired' => AppThemeColors.expired.light,
  'expiring' => AppThemeColors.expiring.light,
  _ => AppThemeColors.fresh.light,
};

Color statusLabelColor(String status) => switch (status) {
  'expired' => AppThemeColors.expired.light,
  'expiring' => AppThemeColors.expiring.light,
  _ => AppThemeColors.fresh.light,
};
String statusLabel(String status, int daysLeft) => switch (status) {
  'expired' => 'Đã hết hạn',
  'expiring' => daysLeft <= 0 ? 'Hết hạn hôm nay' : 'Còn $daysLeft ngày',
  _ => 'Còn $daysLeft ngày',
};
