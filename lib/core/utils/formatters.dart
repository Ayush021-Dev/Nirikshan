import 'package:intl/intl.dart';

/// Centralized formatting so every screen displays dates, durations,
/// distances, and speeds the same way. No widget/BuildContext
/// dependency — pure functions, safe to call from providers or
/// services too (e.g. formatting a value before caching it).
class Formatters {
  Formatters._();

  static final DateFormat _dateOnly = DateFormat('d MMM yyyy');
  static final DateFormat _timeOnly = DateFormat('h:mm a');
  static final DateFormat _dateTime = DateFormat('d MMM yyyy, h:mm a');

  /// e.g. "9 Jul 2026"
  static String date(DateTime dt) => _dateOnly.format(dt.toLocal());

  /// e.g. "6:45 PM"
  static String time(DateTime dt) => _timeOnly.format(dt.toLocal());

  /// e.g. "9 Jul 2026, 6:45 PM"
  static String dateTime(DateTime dt) => _dateTime.format(dt.toLocal());

  /// Relative "time ago" for last_seen / last_updated columns, e.g.
  /// "Just now", "5 min ago", "2 hr ago", falling back to a full date
  /// once it's more than a day old so stale data doesn't read as
  /// something misleadingly recent like "23 hr ago".
  static String timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt.toLocal());
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ago';
    return date(dt);
  }

  /// Duty duration formatting for the duty timer / attendance history,
  /// e.g. Duration(hours: 2, minutes: 5) -> "2h 05m".
  static String duration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
  }

  /// Live duty timer, ticking down to seconds, e.g. "02:05:33".
  static String durationClock(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final hours = two(d.inHours);
    final minutes = two(d.inMinutes.remainder(60));
    final seconds = two(d.inSeconds.remainder(60));
    return '$hours:$minutes:$seconds';
  }

  /// duty_hours numeric column formatting, e.g. 7.5 -> "7.5 hrs".
  static String dutyHours(double hours) {
    final trimmed = hours == hours.roundToDouble()
        ? hours.toInt().toString()
        : hours.toStringAsFixed(1);
    return '$trimmed hrs';
  }

  /// Distance formatting for map/trail UI: meters under 1000, km above.
  static String distance(double meters) {
    if (meters < 1000) return '${meters.round()} m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  /// Speed formatting for tracking screen, e.g. 42.3 -> "42 km/h".
  static String speed(double kph) => '${kph.round()} km/h';

  /// Battery level formatting, clamped defensively in case a stale or
  /// malformed reading slips through (e.g. -1 during a sensor glitch).
  static String battery(int percent) {
    final clamped = percent.clamp(0, 100);
    return '$clamped%';
  }
}