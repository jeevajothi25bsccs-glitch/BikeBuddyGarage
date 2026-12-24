import 'package:material_ui/material_ui.dart';

/// Semantic palette shared by light and dark Material 3 themes.
abstract final class AppColors {
  static const Color seed = Color(0xFF0D6E75);
  static const Color accent = Color(0xFFF59E0B);

  static const Color goodLight = Color(0xFF15803D);
  static const Color goodDark = Color(0xFF4ADE80);
  static const Color dueSoonLight = Color(0xFFB45309);
  static const Color dueSoonDark = Color(0xFFFBBF24);
  static const Color overdueLight = Color(0xFFB91C1C);
  static const Color overdueDark = Color(0xFFF87171);

  static Color healthy(bool isDark) => isDark ? goodDark : goodLight;
  static Color dueSoon(bool isDark) => isDark ? dueSoonDark : dueSoonLight;
  static Color overdue(bool isDark) => isDark ? overdueDark : overdueLight;
}
