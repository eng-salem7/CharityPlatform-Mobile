import 'package:intl/intl.dart';

class DateFormatter {
  static String formatShort(DateTime? dateTime) {
    if (dateTime == null) return '-';
    return DateFormat('yyyy/MM/dd').format(dateTime);
  }

  static String formatDate(DateTime? dateTime) {
    return formatShort(dateTime);
  }

  static bool isExpiringSoon(DateTime? dateTime) {
    if (dateTime == null) return false;
    final diff = dateTime.difference(DateTime.now());
    return diff.inDays >= 0 && diff.inDays <= 3;
  }

  static String formatTime(DateTime? dateTime) {
    if (dateTime == null) return '-';
    return DateFormat('hh:mm a').format(dateTime);
  }

  static String formatWithTime(DateTime? dateTime) {
    if (dateTime == null) return '-';
    return DateFormat('yyyy/MM/dd - hh:mm a').format(dateTime);
  }

  static String timeAgo(DateTime? dateTime) {
    if (dateTime == null) return '-';
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 30) {
      return formatShort(dateTime);
    } else if (difference.inDays > 0) {
      return 'منذ ${difference.inDays} يوم';
    } else if (difference.inHours > 0) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inMinutes > 0) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else {
      return 'الآن';
    }
  }
}
