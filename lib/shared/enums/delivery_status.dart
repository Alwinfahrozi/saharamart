// ================================
// lib/shared/enums/delivery_status.dart
// ================================
enum DeliveryStatus {
  standard,
  express,
}

extension DeliveryStatusExtension on DeliveryStatus {
  String get displayName {
    switch (this) {
      case DeliveryStatus.standard:
        return 'Standar (30 menit)';
      case DeliveryStatus.express:
        return 'Express (15 menit)';
    }
  }

  double get fee {
    switch (this) {
      case DeliveryStatus.standard:
        return 5000;
      case DeliveryStatus.express:
        return 10000;
    }
  }

  String get value {
    return toString().split('.').last;
  }
}