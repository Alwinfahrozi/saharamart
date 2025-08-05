// ================================
// lib/features/home/domain/entities/banner.dart
// ================================
import '../../../../shared/models/base_model.dart';

class Banner extends BaseModel {
  final String id;
  final String title;
  final String description;
  final String image;
  final String? link;
  final bool isActive;
  final int sortOrder;
  final DateTime? startDate;
  final DateTime? endDate;

  Banner({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    this.link,
    required this.isActive,
    required this.sortOrder,
    this.startDate,
    this.endDate,
  });

  factory Banner.fromJson(Map<String, dynamic> json) {
    return Banner(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      link: json['link']?.toString(),
      isActive: json['is_active'] as bool? ?? true,
      sortOrder: _safeInt(json['sort_order']),
      startDate: _parseDateTime(json['start_date']),
      endDate: _parseDateTime(json['end_date']),
    );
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
      // Firebase timestamp (milliseconds since epoch)
      return DateTime.fromMillisecondsSinceEpoch(value);
    } else if (value is String) {
      // ISO string format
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
      'image': image,
      'link': link,
      'is_active': isActive,
      'sort_order': sortOrder,
      'start_date': startDate?.millisecondsSinceEpoch,
      'end_date': endDate?.millisecondsSinceEpoch,
    };
  }

  // Getters for backward compatibility
  String get imageUrl => image;
  String get subtitle => description;

  bool get isValidDate {
    final now = DateTime.now();
    if (startDate != null && now.isBefore(startDate!)) return false;
    if (endDate != null && now.isAfter(endDate!)) return false;
    return true;
  }

  Banner copyWith({
    String? id,
    String? title,
    String? description,
    String? image,
    String? link,
    bool? isActive,
    int? sortOrder,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return Banner(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      image: image ?? this.image,
      link: link ?? this.link,
      isActive: isActive ?? this.isActive,
      sortOrder: sortOrder ?? this.sortOrder,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }
}