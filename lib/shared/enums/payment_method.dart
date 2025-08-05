// ================================
// lib/shared/enums/payment_method.dart
// ================================
enum PaymentMethod {
  cash,
  bankTransfer,
  creditCard,
  ewallet,
}

extension PaymentMethodExtension on PaymentMethod {
  String get displayName {
    switch (this) {
      case PaymentMethod.cash:
        return 'Bayar di Tempat';
      case PaymentMethod.bankTransfer:
        return 'Transfer Bank';
      case PaymentMethod.creditCard:
        return 'Kartu Kredit';
      case PaymentMethod.ewallet:
        return 'E-Wallet';
    }
  }

  String get value {
    return toString().split('.').last;
  }
}
