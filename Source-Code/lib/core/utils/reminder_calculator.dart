import 'dart:math' as math;

import '../../data/models/service_reminder.dart';
import '../../data/models/vehicle.dart';
import 'formatters.dart';

/// Status of a service reminder relative to the current odometer and date.
enum ReminderStatus { good, dueSoon, overdue }

/// Pure, UI-independent evaluation of a single reminder.
class ReminderEvaluation {
  const ReminderEvaluation({
    required this.status,
    required this.healthPercent,
    required this.remainingKm,
    required this.remainingDays,
    required this.projectedDaysByKm,
    required this.primaryMessage,
    required this.detailMessage,
    required this.nextDueLabel,
  });

  final ReminderStatus status;
  final int healthPercent;
  final double? remainingKm;
  final int? remainingDays;
  final double? projectedDaysByKm;
  final String primaryMessage;
  final String detailMessage;
  final String nextDueLabel;

  String get statusKey => switch (status) {
        ReminderStatus.overdue => 'overdue',
        ReminderStatus.dueSoon => 'dueSoon',
        ReminderStatus.good => 'good',
      };

  String get statusLabel => switch (status) {
        ReminderStatus.overdue => 'Overdue',
        ReminderStatus.dueSoon => 'Due soon',
        ReminderStatus.good => 'Healthy',
      };
}

/// Computes dual-trigger (kilometres and days) service due state.
abstract final class ReminderCalculator {
  static ReminderEvaluation evaluate(
    ServiceReminder reminder,
    Vehicle vehicle, {
    DateTime? now,
  }) {
    final DateTime today = now ?? DateTime.now();
    final double? remainingKm = reminder.intervalKm == null
        ? null
        : reminder.lastServiceKm + reminder.intervalKm! - vehicle.odometerKm;
    final int? remainingDays = reminder.intervalDays == null
        ? null
        : reminder.lastServiceDate
            .add(Duration(days: reminder.intervalDays!))
            .difference(DateTime(today.year, today.month, today.day))
            .inDays;

    final double? projectedDaysByKm = remainingKm == null ||
            vehicle.avgDailyKm <= 0
        ? null
        : remainingKm / vehicle.avgDailyKm;

    final bool kmOverdue = remainingKm != null && remainingKm <= 0;
    final bool daysOverdue = remainingDays != null && remainingDays <= 0;
    final bool kmSoon =
        remainingKm != null && remainingKm <= reminder.leadKm && !kmOverdue;
    final bool daysSoon =
        remainingDays != null && remainingDays <= reminder.leadDays && !daysOverdue;

    final ReminderStatus status;
    if (!reminder.isActive) {
      status = ReminderStatus.good;
    } else if (kmOverdue || daysOverdue) {
      status = ReminderStatus.overdue;
    } else if (kmSoon || daysSoon) {
      status = ReminderStatus.dueSoon;
    } else {
      status = ReminderStatus.good;
    }

    final int healthPercent = _healthPercent(
      reminder: reminder,
      remainingKm: remainingKm,
      remainingDays: remainingDays,
      active: reminder.isActive,
    );

    final String primaryMessage = _primaryMessage(
      remainingKm: remainingKm,
      remainingDays: remainingDays,
      status: status,
      unit: 'km',
    );
    final String detailMessage = _detailMessage(
      remainingKm: remainingKm,
      remainingDays: remainingDays,
      projectedDaysByKm: projectedDaysByKm,
      intervalKm: reminder.intervalKm,
      intervalDays: reminder.intervalDays,
    );
    final String nextDueLabel = _nextDueLabel(
      remainingKm: remainingKm,
      remainingDays: remainingDays,
      projectedDaysByKm: projectedDaysByKm,
      status: status,
    );

    return ReminderEvaluation(
      status: status,
      healthPercent: healthPercent,
      remainingKm: remainingKm,
      remainingDays: remainingDays,
      projectedDaysByKm: projectedDaysByKm,
      primaryMessage: primaryMessage,
      detailMessage: detailMessage,
      nextDueLabel: nextDueLabel,
    );
  }

  static int _healthPercent({
    required ServiceReminder reminder,
    required double? remainingKm,
    required int? remainingDays,
    required bool active,
  }) {
    if (!active) return 100;
    final List<double> fractions = <double>[];
    if (remainingKm != null && reminder.intervalKm != null &&
        reminder.intervalKm! > 0) {
      fractions.add((remainingKm / reminder.intervalKm!).clamp(0.0, 1.0));
    }
    if (remainingDays != null && reminder.intervalDays != null &&
        reminder.intervalDays! > 0) {
      fractions.add((remainingDays / reminder.intervalDays!).clamp(0.0, 1.0));
    }
    if (fractions.isEmpty) return 100;
    final double lowest = fractions.reduce(math.min);
    return (lowest * 100).round().clamp(0, 100);
  }

  static String _primaryMessage({
    required double? remainingKm,
    required int? remainingDays,
    required ReminderStatus status,
    required String unit,
  }) {
    final String kmPart = remainingKm == null
        ? ''
        : remainingKm <= 0
            ? '${Formatters.distance(remainingKm.abs(), unit: unit).replaceFirst(' ', '')} over'
            : '${Formatters.distance(remainingKm, unit: unit).replaceFirst(' ', '')} left';
    final String dayPart = remainingDays == null
        ? ''
        : remainingDays <= 0
            ? Formatters.days(remainingDays)
            : '${Formatters.days(remainingDays)} left';

    if (kmPart.isEmpty && dayPart.isEmpty) return 'No interval set';
    if (status == ReminderStatus.overdue) {
      return <String>[kmPart, dayPart]
          .where((String s) => s.contains('over') || s.contains('overdue'))
          .join(' · ');
    }
    if (kmPart.isEmpty) return dayPart;
    if (dayPart.isEmpty) return kmPart;
    return '$kmPart · $dayPart';
  }

  static String _detailMessage({
    required double? remainingKm,
    required int? remainingDays,
    required double? projectedDaysByKm,
    required double? intervalKm,
    required int? intervalDays,
  }) {
    final List<String> parts = <String>[];
    if (intervalKm != null) parts.add('every ${Formatters.distance(intervalKm)}');
    if (intervalDays != null) {
      parts.add(intervalDays == 1 ? 'every day' : 'every $intervalDays days');
    }
    if (projectedDaysByKm != null && remainingKm != null && remainingKm > 0) {
      final int approx = projectedDaysByKm.round();
      parts.add('km due in ~$approx ${approx == 1 ? 'day' : 'days'}');
    }
    if (parts.isEmpty) return 'Dual-trigger reminder';
    return parts.join(' • ');
  }

  static String _nextDueLabel({
    required double? remainingKm,
    required int? remainingDays,
    required double? projectedDaysByKm,
    required ReminderStatus status,
  }) {
    if (status == ReminderStatus.overdue) return 'Service due now';
    final List<double> candidates = <double>[];
    if (remainingDays != null && remainingDays >= 0) {
      candidates.add(remainingDays.toDouble());
    }
    if (projectedDaysByKm != null && projectedDaysByKm >= 0) {
      candidates.add(projectedDaysByKm);
    }
    if (candidates.isEmpty) return 'Not scheduled';
    final int days = candidates.reduce(math.min).round();
    if (days == 0) return 'Due today';
    return 'Next in ~$days ${days == 1 ? 'day' : 'days'}';
  }

  /// Sorts evaluations with the most urgent first.
  static List<T> sortByUrgency<T>(
    List<T> items, {
    required ReminderEvaluation Function(T) evaluator,
  }) {
    int rank(ReminderEvaluation e) => switch (e.status) {
          ReminderStatus.overdue => 0,
          ReminderStatus.dueSoon => 1,
          ReminderStatus.good => 2,
        };
    return <T>[...items]..sort((T a, T b) {
        final ReminderEvaluation ea = evaluator(a);
        final ReminderEvaluation eb = evaluator(b);
        final int byRank = rank(ea).compareTo(rank(eb));
        if (byRank != 0) return byRank;
        return ea.healthPercent.compareTo(eb.healthPercent);
      });
  }
}
