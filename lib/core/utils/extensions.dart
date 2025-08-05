// ================================
// lib/core/utils/extensions.dart
// ================================
import 'dart:math';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

extension StringExtensions on String {
  // Capitalize first letter
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }

  // Title case (capitalize each word)
  String toTitleCase() {
    return split(' ').map((word) => word.capitalize()).join(' ');
  }

  // Check if string is numeric
  bool get isNumeric {
    return double.tryParse(this) != null;
  }

  // Check if string is valid email - FIXED
  bool get isValidEmail {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);
  }

  // Remove HTML tags
  String removeHtmlTags() {
    return replaceAll(RegExp(r'<[^>]*>'), '');
  }

  // Truncate with ellipsis
  String truncate(int length) {
    return this.length <= length ? this : substring(0, length) + '...';
  }
}

extension DoubleExtensions on double {
  // Format as currency - FIXED
  String toCurrency() {
    return 'Rp ' + toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match match) => match[1]! + '.',
    );
  }

  // Format as percentage
  String toPercentage({int decimals = 0}) {
    return (this * 100).toStringAsFixed(decimals) + '%';
  }
}

extension DateTimeExtensions on DateTime {
  // Check if date is today
  bool get isToday {
    final now = DateTime.now();
    return day == now.day && month == now.month && year == now.year;
  }

  // Check if date is yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return day == yesterday.day && month == yesterday.month && year == yesterday.year;
  }

  // Check if date is this week
  bool get isThisWeek {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    return isAfter(startOfWeek) && isBefore(endOfWeek);
  }

  // Format for display - FIXED
  String toDisplayString() {
    if (isToday) return 'Hari ini';
    if (isYesterday) return 'Kemarin';
    return day.toString() + '/' + month.toString() + '/' + year.toString();
  }

  // Time ago format
  String timeAgo() {
    final now = DateTime.now();
    final difference = now.difference(this);

    if (difference.inDays > 365) {
      return (difference.inDays / 365).floor().toString() + ' tahun yang lalu';
    } else if (difference.inDays > 30) {
      return (difference.inDays / 30).floor().toString() + ' bulan yang lalu';
    } else if (difference.inDays > 0) {
      return difference.inDays.toString() + ' hari yang lalu';
    } else if (difference.inHours > 0) {
      return difference.inHours.toString() + ' jam yang lalu';
    } else if (difference.inMinutes > 0) {
      return difference.inMinutes.toString() + ' menit yang lalu';
    } else {
      return 'Baru saja';
    }
  }
}

extension BuildContextExtensions on BuildContext {
  // Theme shortcuts
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  // MediaQuery shortcuts
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get screenSize => MediaQuery.of(this).size;
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  EdgeInsets get padding => MediaQuery.of(this).padding;
  bool get isKeyboardOpen => MediaQuery.of(this).viewInsets.bottom > 0;

  // Show snackbar
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Show loading dialog
  void showLoadingDialog() {
    showDialog(
      context: this,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  // Hide dialog
  void hideDialog() {
    Navigator.of(this).pop();
  }
}

extension ListExtensions on List {
  // Check if list is null or empty
  bool get isNullOrEmpty => isEmpty;

  // Get safe element at index
  T? safeGet<T>(int index) {
    if (index < 0 || index >= length) return null;
    return this[index] as T?;
  }
}