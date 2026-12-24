import 'dart:ui';

import '../theme/app_colors.dart';

/// Formatting helpers for distance, dates, money and health status.
abstract final class Formatters {
  static String distance(double km, {String unit = 'km'}) {
    if (unit == 'mi') {
      return '${(km * 0.621371).round()} mi';
    }
    final double rounded = km >= 1000 ? (km / 1000).roundToDouble() : km.roundToDouble();
    final String value = rounded == rounded.toInt()
        ? rounded.toInt().toString()
        : rounded.toStringAsFixed(1);
    return '$value km';
  }

  static double toKm(double value, {String unit = 'km'}) =>
      unit == 'mi' ? value / 0.621371 : value;

  static String money(double amount, {String symbol = '₹'}) {
    final bool whole = amount == amount.roundToDouble();
    final String value = whole
        ? amount.round().toString()
        : amount.toStringAsFixed(2);
    return '$symbol$value';
  }

  static String priceRange(
    double min,
    double max, {
    String symbol = '₹',
  }) =>
      '${money(min, symbol: symbol)} – ${money(max, symbol: symbol)}';

  static String date(DateTime value) {
    const List<String> months = <String>[
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${value.day} ${months[value.month - 1]} ${value.year}';
  }

  static String shortDate(DateTime value) {
    const List<String> months = <String>[
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${value.day} ${months[value.month - 1]}';
  }

  static String days(int days) {
    final int absDays = days.abs();
    if (absDays == 0) return 'today';
    if (absDays == 1) return days < 0 ? '1 day overdue' : '1 day';
    return days < 0 ? '$absDays days overdue' : '$absDays days';
  }

  static Color statusColor(String status, {required bool isDark}) {
    switch (status) {
      case 'overdue':
        return AppColors.overdue(isDark);
      case 'dueSoon':
        return AppColors.dueSoon(isDark);
      default:
        return AppColors.healthy(isDark);
    }
  }
}
