// ================================
// lib/features/auth/domain/entities/user.dart
// ================================
import '../../../../shared/models/base_model.dart';

class User extends BaseModel {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? avatar;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatar,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    print('🟡 Raw JSON data: $json');

    try {
      return User(
        id: _safeString(json['id']),
        name: _safeString(json['name']),
        email: _safeString(json['email']),
        phone: _safeStringNullable(json['phone']),
        avatar: _safeStringNullable(json['avatar']),
        createdAt: _parseDateTime(json['created_at']),
        updatedAt: _parseDateTime(json['updated_at']),
      );
    } catch (e) {
      print('🔴 Error in User.fromJson: $e');
      // Return safe default user
      return User(
        id: 'unknown',
        name: 'Unknown User',
        email: 'unknown@example.com',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
  }

  // Safe string conversion helpers
  static String _safeString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  static String? _safeStringNullable(dynamic value) {
    if (value == null || value == '') return null;
    return value.toString();
  }

  // Helper method to parse different datetime formats
  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();

    // Handle Firebase ServerValue.timestamp format
    if (value is Map && value['.sv'] == 'timestamp') {
      return DateTime.now(); // Use current time as fallback
    }

    if (value is int) {
      // Firebase timestamp (milliseconds since epoch)
      return DateTime.fromMillisecondsSinceEpoch(value);
    } else if (value is String) {
      // ISO string format
      try {
        return DateTime.parse(value);
      } catch (e) {
        return DateTime.now();
      }
    } else {
      return DateTime.now();
    }
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // For Firebase - returns timestamp format
  Map<String, dynamic> toFirebaseJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? avatar,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}