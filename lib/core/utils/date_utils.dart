// ================================
// lib/core/utils/date_utils.dart
// ================================
import 'package:intl/intl.dart';

class AppDateUtils {
  static const String defaultDateFormat = 'dd/MM/yyyy';
  static const String defaultDateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String displayDateFormat = 'dd MMM yyyy';
  static const String displayDateTimeFormat = 'dd MMM yyyy, HH:mm';
  static const String timeFormat = 'HH:mm';

  // Format date to string
  static String formatDate(DateTime date, {String format = defaultDateFormat}) {
    try {
      return DateFormat(format, 'id_ID').format(date);
    } catch (e) {
      return DateFormat(defaultDateFormat).format(date);
    }
  }

  // Parse string to date
  static DateTime? parseDate(String dateString, {String format = defaultDateFormat}) {
    try {
      return DateFormat(format, 'id_ID').parse(dateString);
    } catch (e) {
      return null;
    }
  }

  // Get start of day
  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  // Get end of day
  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }

  // Get start of week
  static DateTime startOfWeek(DateTime date) {
    final monday = date.subtract(Duration(days: date.weekday - 1));
    return startOfDay(monday);
  }

  // Get end of week
  static DateTime endOfWeek(DateTime date) {
    final sunday = date.add(Duration(days: 7 - date.weekday));
    return endOfDay(sunday);
  }

  // Get start of month
  static DateTime startOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  // Get end of month
  static DateTime endOfMonth(DateTime date) {
    final nextMonth = DateTime(date.year, date.month + 1, 1);
    return nextMonth.subtract(const Duration(days: 1));
  }

  // Check if two dates are the same day
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  // Get age from birth date
  static int getAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;

    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }

    return age;
  }

  // Get days between two dates
  static int daysBetween(DateTime start, DateTime end) {
    return end.difference(start).inDays;
  }

  // Get readable time difference
  static String getReadableTimeDifference(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'Baru saja';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} menit yang lalu';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} jam yang lalu';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} hari yang lalu';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks minggu yang lalu';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months bulan yang lalu';
    } else {
      final years = (difference.inDays / 365).floor();
      return '$years tahun yang lalu';
    }
  }

  // Get Indonesian day name
  static String getIndonesianDayName(DateTime date) {
    const dayNames = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu'
    ];
    return dayNames[date.weekday - 1];
  }

  // Get Indonesian month name
  static String getIndonesianMonthName(DateTime date) {
    const monthNames = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];
    return monthNames[date.month - 1];
  }

  // Format for order tracking
  static String formatOrderTime(DateTime dateTime) {
    final now = DateTime.now();

    if (isSameDay(dateTime, now)) {
      return 'Hari ini, ${formatDate(dateTime, format: timeFormat)}';
    } else if (isSameDay(dateTime, now.subtract(const Duration(days: 1)))) {
      return 'Kemarin, ${formatDate(dateTime, format: timeFormat)}';
    } else {
      return formatDate(dateTime, format: displayDateTimeFormat);
    }
  }

  // Get delivery date range
  static String getDeliveryDateRange(DateTime startDate, {int durationMinutes = 30}) {
    final endDate = startDate.add(Duration(minutes: durationMinutes));

    if (isSameDay(startDate, DateTime.now())) {
      return '${formatDate(startDate, format: timeFormat)} - ${formatDate(endDate, format: timeFormat)}';
    } else {
      return '${formatDate(startDate, format: displayDateTimeFormat)} - ${formatDate(endDate, format: timeFormat)}';
    }
  }
}

