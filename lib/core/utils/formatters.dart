// ================================
// lib/core/utils/formatters.dart
// ================================
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Remove all non-digit characters
    String digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (digitsOnly.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Format as currency
    final number = int.parse(digitsOnly);
    final formatter = NumberFormat('#,###', 'id_ID');
    final formatted = 'Rp ${formatter.format(number)}';

    return newValue.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final text = newValue.text;

    // Remove all non-digit characters except +
    String digitsOnly = text.replaceAll(RegExp(r'[^0-9+]'), '');

    // Ensure it starts with +62, 62, or 0
    if (digitsOnly.startsWith('8')) {
      digitsOnly = '0$digitsOnly';
    }

    return newValue.copyWith(
      text: digitsOnly,
      selection: TextSelection.collapsed(offset: digitsOnly.length),
    );
  }
}

class QuantityInputFormatter extends TextInputFormatter {
  final int maxValue;

  QuantityInputFormatter({this.maxValue = 999});

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    final number = int.tryParse(newValue.text);
    if (number == null || number < 1) {
      return oldValue;
    }

    if (number > maxValue) {
      return oldValue;
    }

    return newValue;
  }
}
