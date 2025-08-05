// ================================
// lib/features/cart/domain/entities/cart.dart
// ================================
import '../../../../shared/models/base_model.dart';
import 'cart_item.dart';

class Cart extends BaseModel {
  final List<CartItem> items;
  final DateTime updatedAt;

  Cart({
    required this.items,
    required this.updatedAt,
  });

  factory Cart.fromJson(Map<String, dynamic> json) {
    return Cart(
      items: (json['items'] as List)
          .map((item) => CartItem.fromJson(item))
          .toList(),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  factory Cart.empty() {
    return Cart(
      items: [],
      updatedAt: DateTime.now(),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'items': items.map((item) => item.toJson()).toList(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalPrice);

  double get deliveryFee => subtotal >= 50000 ? 0 : 5000; // Free delivery for orders ≥ 50k

  double get total => subtotal + deliveryFee;

  String get subtotalFormatted => 'Rp ${subtotal.toStringAsFixed(0)}';
  String get deliveryFeeFormatted => 'Rp ${deliveryFee.toStringAsFixed(0)}';
  String get totalFormatted => 'Rp ${total.toStringAsFixed(0)}';

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;

  Cart copyWith({
    List<CartItem>? items,
    DateTime? updatedAt,
  }) {
    return Cart(
      items: items ?? this.items,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
