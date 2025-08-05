// ================================
// lib/shared/models/base_model.dart
// ================================
abstract class BaseModel {
  Map<String, dynamic> toJson();

  @override
  String toString() => toJson().toString();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is BaseModel &&
              runtimeType == other.runtimeType &&
              toString() == other.toString();

  @override
  int get hashCode => toString().hashCode;
}