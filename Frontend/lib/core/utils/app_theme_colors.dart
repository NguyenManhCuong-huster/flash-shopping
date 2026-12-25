import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Một biến màu lưu cùng lúc giá trị sáng và tối.
/// Giống biến CSS: --primary: light dark(...)
class AppThemeColor {
  const AppThemeColor({required this.light, required this.dark});

  /// Giá trị khi ứng dụng ở chế độ sáng.
  final Color light;

  /// Giá trị khi ứng dụng ở chế độ tối.
  final Color dark;

  /// Trả về màu phù hợp với Brightness hiện tại của [context].
  Color resolve(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

class AppThemeGradient {
  const AppThemeGradient({required this.light, required this.dark});

  /// Giá trị khi ứng dụng ở chế độ sáng.
  final Gradient light;

  /// Giá trị khi ứng dụng ở chế độ tối.
  final Gradient dark;

  /// Trả về gradient phù hợp với Brightness hiện tại của [context].
  Gradient resolve(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// Tổng hợp tất cả màu của ứng dụng, mỗi màu lưu cả hai chế độ sáng và tối.
/// Widget chỉ cần gọi `AppThemeColors.primary.resolve(context)`.
class AppThemeColors {
  AppThemeColors._();

  // ===== Brand =====
  static const AppThemeColor primary = AppThemeColor(
    light: AppColor.emerald500,
    dark: AppColor.emerald500,
  );
  static const AppThemeColor secondary = AppThemeColor(
    light: AppColor.amber500,
    dark: AppColor.amber500,
  );
  static const AppThemeColor accent = AppThemeColor(
    light: AppColor.blue500,
    dark: AppColor.blue500,
  );

  // ===== Nền / Chữ / Viền =====
  static const AppThemeColor background = AppThemeColor(
    light: AppColor.slate100,
    dark: AppColor.slate950,
  );
  static const AppThemeColor surface = AppThemeColor(
    light: AppColor.slate50,
    dark: AppColor.slate900,
  );
  static const AppThemeColor mutedBackground = AppThemeColor(
    light: AppColor.slate400,
    dark: AppColor.slate600,
  );
  static const AppThemeColor slateCard = AppThemeColor(
    light: AppColor.slate50,
    dark: AppColor.slate950,
  );
  static const AppThemeColor amberCard = AppThemeColor(
    light: AppColor.amber50,
    dark: AppColor.amber950,
  );
  static const AppThemeColor emeraldCard = AppThemeColor(
    light: AppColor.emerald50,
    dark: AppColor.emerald950,
  );
  static const AppThemeColor redCard = AppThemeColor(
    light: AppColor.red50,
    dark: AppColor.red950,
  );
  static const AppThemeColor title = AppThemeColor(
    light: AppColor.emerald600,
    dark: AppColor.emerald400,
  );
  static const AppThemeColor text = AppThemeColor(
    light: AppColor.slate800,
    dark: AppColor.slate200,
  );
  static const AppThemeColor mutedText = AppThemeColor(
    light: AppColor.slate600,
    dark: AppColor.slate400,
  );
  static const AppThemeColor onPrimary = AppThemeColor(
    light: AppColor.white,
    dark: AppColor.slate900,
  );
  static const AppThemeColor slateBorder = AppThemeColor(
    light: AppColor.slate200,
    dark: AppColor.slate800,
  );
  static const AppThemeColor amberBorder = AppThemeColor(
    light: AppColor.amber200,
    dark: AppColor.amber800,
  );
  static const AppThemeColor emeraldBorder = AppThemeColor(
    light: AppColor.emerald200,
    dark: AppColor.emerald800,
  );
  static const AppThemeColor redBorder = AppThemeColor(
    light: AppColor.red200,
    dark: AppColor.red800,
  );
  static const AppThemeColor blueCard = AppThemeColor(
    light: AppColor.blue50,
    dark: AppColor.blue950,
  );
  static const AppThemeColor blueBorder = AppThemeColor(
    light: AppColor.blue200,
    dark: AppColor.blue800,
  );
  static const AppThemeColor purpleBorder = AppThemeColor(
    light: AppColor.purple200,
    dark: AppColor.purple800,
  );
  static const AppThemeColor shadow = AppThemeColor(
    light: AppColor.slate200,
    dark: AppColor.slate800,
  );
  static const AppThemeColor inputFill = AppThemeColor(
    light: Color(0xFFF9FAFB),
    dark: Color(0xFF1F2937),
  );
  static const AppThemeColor divider = AppThemeColor(
    light: AppColor.slate200,
    dark: AppColor.slate800,
  );
  static const AppThemeColor navigationBar = AppThemeColor(
    light: AppColor.emerald100,
    dark: AppColor.emerald900,
  );

  // ===== Semantic =====
  static const AppThemeColor success = AppThemeColor(
    light: Color(0xFF10B981),
    dark: Color(0xFF34D399),
  );
  static const AppThemeColor warning = AppThemeColor(
    light: Color(0xFFF59E0B),
    dark: Color(0xFFFBBF24),
  );
  static const AppThemeColor info = AppThemeColor(
    light: Color(0xFF3B82F6),
    dark: Color(0xFF60A5FA),
  );
  static const AppThemeColor danger = AppThemeColor(
    light: AppColor.red500,
    dark: AppColor.red500,
  );
  static const AppThemeColor error = AppThemeColor(
    light: AppColor.red500,
    dark: AppColor.red500,
  );

  // ===== Trạng thái hạn dùng =====
  static const AppThemeColor expired = AppThemeColor(
    light: Color(0xFFC62828),
    dark: Color(0xFFF87171),
  );
  static const AppThemeColor expiring = AppThemeColor(
    light: Color(0xFFEF6C00),
    dark: Color(0xFFFB923C),
  );
  static const AppThemeColor fresh = AppThemeColor(
    light: Color(0xFF2E7D32),
    dark: Color(0xFF4ADE80),
  );

  // ===== Badge colors =====
  static const AppThemeColor amberBadge = AppThemeColor(
    light: AppColor.amber50,
    dark: AppColor.amber950,
  );
  static const AppThemeColor amberBadgeLabel = AppThemeColor(
    light: AppColor.amber600,
    dark: AppColor.amber400,
  );
  static const AppThemeColor redBadge = AppThemeColor(
    light: AppColor.red50,
    dark: AppColor.red950,
  );
  static const AppThemeColor redBadgeLabel = AppThemeColor(
    light: AppColor.red600,
    dark: AppColor.red400,
  );
  static const AppThemeColor emeraldBadge = AppThemeColor(
    light: AppColor.emerald50,
    dark: AppColor.emerald950,
  );
  static const AppThemeColor emeraldBadgeLabel = AppThemeColor(
    light: AppColor.emerald600,
    dark: AppColor.emerald400,
  );
  static const AppThemeColor greenBadge = AppThemeColor(
    light: AppColor.green50,
    dark: AppColor.green950,
  );
  static const AppThemeColor greenBadgeLabel = AppThemeColor(
    light: AppColor.green600,
    dark: AppColor.green400,
  );
  static const AppThemeColor blueBadge = AppThemeColor(
    light: AppColor.blue50,
    dark: AppColor.blue950,
  );
  static const AppThemeColor blueBadgeLabel = AppThemeColor(
    light: AppColor.blue600,
    dark: AppColor.blue400,
  );
  static const AppThemeColor purpleBadge = AppThemeColor(
    light: AppColor.purple50,
    dark: AppColor.purple950,
  );
  static const AppThemeColor purpleBadgeLabel = AppThemeColor(
    light: AppColor.purple600,
    dark: AppColor.purple400,
  );
  static const AppThemeColor slateBadge = AppThemeColor(
    light: AppColor.slate50,
    dark: AppColor.slate950,
  );
  static const AppThemeColor slateBadgeLabel = AppThemeColor(
    light: AppColor.slate600,
    dark: AppColor.slate400,
  );

  // ===== Gradient colors =====
  static const AppThemeGradient backGroundGradient = AppThemeGradient(
    light: LinearGradient(
      colors: [AppColor.emerald100, AppColor.slate100, AppColor.slate100],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    dark: LinearGradient(
      colors: [AppColor.emerald950, AppColor.slate950, AppColor.slate950],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
  );
  static const AppThemeGradient amberGradient = AppThemeGradient(
    light: LinearGradient(
      colors: [AppColor.amber100, AppColor.amber50],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    dark: LinearGradient(
      colors: [AppColor.amber900, AppColor.amber950],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );
  static const AppThemeGradient emeraldGradient = AppThemeGradient(
    light: LinearGradient(
      colors: [AppColor.emerald100, AppColor.emerald50],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    dark: LinearGradient(
      colors: [AppColor.emerald800, AppColor.emerald700],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );
}
