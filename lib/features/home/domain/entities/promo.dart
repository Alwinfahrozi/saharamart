// ================================
// lib/features/home/domain/entities/promo.dart
// ================================
import '../../../../shared/models/base_model.dart';

class Promo extends BaseModel {
  final String id;
  final String title;
  final String description;
  final String code;
  final String type; // 'percentage' or 'fixed'
  final double value;
  final double? minOrder;
  final double? maxDiscount;
  final int? usageLimit;
  final int usedCount;
  final bool isActive;
  final DateTime? startDate;
  final DateTime? endDate;

  Promo({
    required this.id,
    required this.title,
    required this.description,
    required this.code,
    required this.type,
    required this.value,
    this.minOrder,
    this.maxDiscount,
    this.usageLimit,
    required this.usedCount,
    required this.isActive,
    this.startDate,
    this.endDate,
  });

  factory Promo.fromJson(Map<String, dynamic> json) {
    return Promo(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      type: json['type']?.toString() ?? 'fixed',
      value: _safeDouble(json['value']),
      minOrder: json['min_order'] != null ? _safeDouble(json['min_order']) : null,
      maxDiscount: json['max_discount'] != null ? _safeDouble(json['max_discount']) : null,
      usageLimit: json['usage_limit'] as int?,
      usedCount: _safeInt(json['used_count']),
      isActive: json['is_active'] as bool? ?? true,
      startDate: _parseDateTime(json['start_date']),
      endDate: _parseDateTime(json['end_date']),
    );
  }

  static double _safeDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _safeInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;

    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    } else if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'code': code,
      'type': type,
      'value': value,
      'min_order': minOrder,
      'max_discount': maxDiscount,
      'usage_limit': usageLimit,
      'used_count': usedCount,
      'is_active': isActive,
      'start_date': startDate?.millisecondsSinceEpoch,
      'end_date': endDate?.millisecondsSinceEpoch,
    };
  }

  // Getters for backward compatibility
  String get imageUrl => ''; // Promo tidak punya image di data
  String get discountDisplay {
    if (type == 'percentage') {
      return '${value.toInt()}%';
    } else {
      return 'Rp ${value.toStringAsFixed(0)}';
    }
  }

  bool get isValidDate {
    final now = DateTime.now();
    if (startDate != null && now.isBefore(startDate!)) return false;
    if (endDate != null && now.isAfter(endDate!)) return false;
    return true;
  }

  bool get isAvailable {
    if (!isActive) return false;
    if (!isValidDate) return false;
    if (usageLimit != null && usedCount >= usageLimit!) return false;
    return true;
  }
}