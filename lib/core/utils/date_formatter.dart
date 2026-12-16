import 'package:intl/intl.dart';

/// Turns a timestamp into the short relative label the feed shows.
///
/// `now` is a parameter rather than a call to DateTime.now() so the tests can pin
/// a moment and check the wording.
class DateFormatter {
  const DateFormatter._();

  static String relative(DateTime time, {DateTime? now}) {
    final DateTime reference = now ?? DateTime.now();
    final Duration difference = reference.difference(time);

    if (difference.isNegative || difference.inSeconds < 60) {
      return 'Just now';
    }
    if (difference.inMinutes < 60) {
      final int minutes = difference.inMinutes;
      return minutes == 1 ? '1 minute ago' : '$minutes minutes ago';
    }
    if (difference.inHours < 24) {
      final int hours = difference.inHours;
      return hours == 1 ? '1 hour ago' : '$hours hours ago';
    }
    if (difference.inDays < 7) {
      final int days = difference.inDays;
      return days == 1 ? 'Yesterday' : '$days days ago';
    }
    return DateFormat('d MMM yyyy').format(time);
  }
}
