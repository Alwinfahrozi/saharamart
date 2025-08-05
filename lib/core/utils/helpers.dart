// ================================
// lib/core/utils/helpers.dart - COMPLETE FIXED VERSION
// ================================
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../../shared/enums/order_status.dart';

class Helpers {
  // Static Timer untuk debounce functionality
  static Timer? _debounceTimer;

  // Format currency dengan format Indonesia
  static String formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  // Format currency tanpa symbol (untuk perhitungan)
  static String formatCurrencyNumber(double amount) {
    final formatter = NumberFormat('#,###', 'id_ID');
    return formatter.format(amount);
  }

  // Format date dengan pattern kustom
  static String formatDate(DateTime date, {String pattern = 'dd MMM yyyy'}) {
    try {
      final formatter = DateFormat(pattern, 'id_ID');
      return formatter.format(date);
    } catch (e) {
      // Fallback ke format default jika pattern error
      final formatter = DateFormat('dd/MM/yyyy');
      return formatter.format(date);
    }
  }

  // Format date dengan time
  static String formatDateTime(DateTime dateTime, {String pattern = 'dd MMM yyyy, HH:mm'}) {
    try {
      final formatter = DateFormat(pattern, 'id_ID');
      return formatter.format(dateTime);
    } catch (e) {
      // Fallback format
      final formatter = DateFormat('dd/MM/yyyy HH:mm');
      return formatter.format(dateTime);
    }
  }

  // Format relative time (e.g., "2 jam yang lalu")
  static String formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return '$years tahun yang lalu';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months bulan yang lalu';
    } else if (difference.inDays > 7) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks minggu yang lalu';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} hari yang lalu';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} jam yang lalu';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} menit yang lalu';
    } else {
      return 'Baru saja';
    }
  }

  // Calculate discount percentage
  static int calculateDiscountPercentage(double originalPrice, double discountedPrice) {
    if (originalPrice <= 0) return 0;
    return (((originalPrice - discountedPrice) / originalPrice) * 100).round();
  }

  // Calculate discount amount
  static double calculateDiscountAmount(double originalPrice, double discountedPrice) {
    if (originalPrice <= discountedPrice) return 0.0;
    return originalPrice - discountedPrice;
  }

  // Get order status color - FIXED RETURN TYPE
  static Color getOrderStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return AppColors.warning;
      case OrderStatus.confirmed:
      case OrderStatus.preparing:
        return AppColors.info;
      case OrderStatus.onTheWay:
        return AppColors.primaryGreen;
      case OrderStatus.delivered:
        return AppColors.success;
      case OrderStatus.cancelled:
        return AppColors.error;
    }
  }

  // Get order status icons
  static IconData getOrderStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.access_time;
      case OrderStatus.confirmed:
        return Icons.check_circle_outline;
      case OrderStatus.preparing:
        return Icons.restaurant;
      case OrderStatus.onTheWay:
        return Icons.delivery_dining;
      case OrderStatus.delivered:
        return Icons.check_circle;
      case OrderStatus.cancelled:
        return Icons.cancel;
    }
  }

  // Truncate text dengan ellipsis
  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  // Truncate text by words
  static String truncateWords(String text, int maxWords) {
    final words = text.split(' ');
    if (words.length <= maxWords) return text;
    return '${words.take(maxWords).join(' ')}...';
  }

  // Check if string is valid URL
  static bool isValidUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }

  // Generate random string - IMPROVED VERSION
  static String generateRandomString(int length) {
    const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return String.fromCharCodes(
      List.generate(length, (index) => chars.codeUnitAt(random.nextInt(chars.length))),
    );
  }

  // Generate random ID with prefix
  static String generateId(String prefix) {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final randomString = generateRandomString(4);
    return '${prefix}_${timestamp}_$randomString';
  }

  // Debounce function for search - FIXED IMPLEMENTATION
  static void debounce(VoidCallback action, Duration delay) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(delay, action);
  }

  // Cancel debounce timer
  static void cancelDebounce() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
  }

  // Calculate delivery time estimate
  static String getDeliveryTimeEstimate(bool isExpress) {
    if (isExpress) {
      return '15-30 menit';
    } else {
      return '30-60 menit';
    }
  }

  // Get delivery fee based on distance and type
  static double getDeliveryFee(double distance, bool isExpress) {
    const double baseRate = 5000.0;
    const double expressMultiplier = 2.0;
    const double distanceRate = 1000.0; // per km

    double fee = baseRate + (distance * distanceRate);

    if (isExpress) {
      fee *= expressMultiplier;
    }

    return fee;
  }

  // Get greeting based on time
  static String getGreeting() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return 'Selamat pagi';
    } else if (hour >= 12 && hour < 15) {
      return 'Selamat siang';
    } else if (hour >= 15 && hour < 18) {
      return 'Selamat sore';
    } else {
      return 'Selamat malam';
    }
  }

  // Get time-based emoji
  static String getTimeEmoji() {
    final hour = DateTime.now().hour;

    if (hour >= 6 && hour < 12) {
      return '🌅'; // Sunrise
    } else if (hour >= 12 && hour < 17) {
      return '☀️'; // Sun
    } else if (hour >= 17 && hour < 19) {
      return '🌇'; // Sunset
    } else {
      return '🌙'; // Moon
    }
  }

  // Validate Indonesian phone number
  static bool isValidIndonesianPhone(String phone) {
    // Remove all non-digit characters
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');

    // Check various Indonesian phone formats
    final patterns = [
      RegExp(r'^08[1-9][0-9]{6,10}$'), // 08xxxxxxxxxx
      RegExp(r'^628[1-9][0-9]{6,10}$'), // 628xxxxxxxxxx
      RegExp(r'^\+628[1-9][0-9]{6,10}$'), // +628xxxxxxxxxx
    ];

    return patterns.any((pattern) => pattern.hasMatch(phone));
  }

  // Format phone number untuk display
  static String formatPhoneNumber(String phone) {
    // Remove all non-digit characters
    String cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');

    // Convert to standard format
    if (cleanPhone.startsWith('08')) {
      cleanPhone = '+62${cleanPhone.substring(1)}';
    } else if (cleanPhone.startsWith('628')) {
      cleanPhone = '+$cleanPhone';
    } else if (!cleanPhone.startsWith('+62')) {
      cleanPhone = '+62$cleanPhone';
    }

    return cleanPhone;
  }

  // Calculate estimated arrival time
  static DateTime calculateEstimatedArrival(bool isExpress) {
    final now = DateTime.now();
    final minutes = isExpress ? 20 : 45; // Average time
    return now.add(Duration(minutes: minutes));
  }

  // Get business hours status
  static Map<String, dynamic> getBusinessHoursStatus() {
    final now = DateTime.now();
    final hour = now.hour;

    // Business hours: 6:00 - 22:00
    const openHour = 6;
    const closeHour = 22;

    bool isOpen = hour >= openHour && hour < closeHour;

    String message;
    if (isOpen) {
      final remainingHours = closeHour - hour;
      if (remainingHours <= 2) {
        message = 'Tutup dalam $remainingHours jam';
      } else {
        message = 'Buka sampai ${closeHour}:00';
      }
    } else {
      if (hour < openHour) {
        final hoursUntilOpen = openHour - hour;
        message = 'Buka dalam $hoursUntilOpen jam';
      } else {
        final hoursUntilOpen = 24 - hour + openHour;
        message = 'Buka dalam $hoursUntilOpen jam';
      }
    }

    return {
      'isOpen': isOpen,
      'message': message,
      'openHour': openHour,
      'closeHour': closeHour,
    };
  }

  // Convert bytes to human readable format
  static String formatBytes(int bytes, {int decimals = 1}) {
    if (bytes <= 0) return '0 B';

    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    final i = (log(bytes) / log(1024)).floor();

    return '${(bytes / pow(1024, i)).toStringAsFixed(decimals)} ${suffixes[i]}';
  }

  // Validate email format
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Get initials from name
  static String getInitials(String name) {
    final words = name.trim().split(' ');
    if (words.length == 1) {
      return words[0].substring(0, min(2, words[0].length)).toUpperCase();
    }
    return words.take(2).map((word) => word[0]).join().toUpperCase();
  }

  // Calculate rating stars
  static Map<String, dynamic> calculateRatingStars(double rating) {
    final fullStars = rating.floor();
    final hasHalfStar = (rating - fullStars) >= 0.5;
    final emptyStars = 5 - fullStars - (hasHalfStar ? 1 : 0);

    return {
      'fullStars': fullStars,
      'hasHalfStar': hasHalfStar,
      'emptyStars': emptyStars,
      'rating': rating,
    };
  }

  // Format large numbers (1K, 1M, etc.)
  static String formatLargeNumber(int number) {
    if (number < 1000) return number.toString();
    if (number < 1000000) return '${(number / 1000).toStringAsFixed(1)}K';
    if (number < 1000000000) return '${(number / 1000000).toStringAsFixed(1)}M';
    return '${(number / 1000000000).toStringAsFixed(1)}B';
  }

  // Clean up resources
  static void dispose() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
  }
}