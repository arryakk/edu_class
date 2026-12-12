import 'package:flutter/material.dart';

/// Utility functions for formatting and evaluating dates/times in the user's device local timezone.
class DeviceTimeHelper {
  static const List<String> _dayNames = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _monthShortNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// Returns the Indonesian day name matching [dateTime]'s local weekday.
  static String dayName([DateTime? dateTime]) {
    final local = (dateTime ?? DateTime.now()).toLocal();
    return _dayNames[local.weekday - 1];
  }

  /// Returns the device timezone label (e.g. WIB, WITA, WIT, or local abbreviation).
  static String timeZoneLabel([DateTime? dateTime]) {
    final local = (dateTime ?? DateTime.now()).toLocal();
    final raw = local.timeZoneName.trim();
    if (raw.isNotEmpty) return raw;
    final offsetHours = local.timeZoneOffset.inHours;
    if (offsetHours == 7) return 'WIB';
    if (offsetHours == 8) return 'WITA';
    if (offsetHours == 9) return 'WIT';
    final sign = offsetHours >= 0 ? '+' : '';
    return 'UTC$sign$offsetHours';
  }

  /// Formats [dateTime] as `Hari, DD MMM YYYY` in device local time.
  static String formatFullDate([DateTime? dateTime]) {
    final local = (dateTime ?? DateTime.now()).toLocal();
    final day = dayName(local);
    final month = _monthShortNames[local.month - 1];
    return '$day, ${local.day} $month ${local.year}';
  }

  /// Formats [dateTime] as `HH:mm` or `HH:mm:ss` with device timezone label.
  static String formatTime(
    DateTime dateTime, {
    bool includeSeconds = false,
    bool includeZone = true,
  }) {
    final local = dateTime.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    final s = local.second.toString().padLeft(2, '0');
    final clock = includeSeconds ? '$h:$m:$s' : '$h:$m';
    return includeZone ? '$clock ${timeZoneLabel(local)}' : clock;
  }

  /// Formats a [TimeOfDay] as `HH:mm`.
  static String formatTimeOfDay(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Formats start and end times with the device's current timezone.
  static String formatTimeRange(TimeOfDay start, TimeOfDay end) {
    return '${formatTimeOfDay(start)} - ${formatTimeOfDay(end)} ${timeZoneLabel()}';
  }

  /// Evaluates whether a schedule slot matches today's device day and returns its status:
  /// `'ongoing'`, `'upcoming'`, `'finished'`, or `'other_day'`.
  static String evaluateScheduleStatus({
    required String day,
    required int startMinutes,
    required int endMinutes,
    DateTime? now,
  }) {
    final local = (now ?? DateTime.now()).toLocal();
    if (day != dayName(local)) return 'other_day';

    final currentMinutes = local.hour * 60 + local.minute;
    if (currentMinutes >= startMinutes && currentMinutes <= endMinutes) {
      return 'ongoing';
    } else if (currentMinutes < startMinutes) {
      return 'upcoming';
    }
    return 'finished';
  }
}
