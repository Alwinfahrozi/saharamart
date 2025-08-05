// ================================
// lib/core/constants/app_constants.dart
// ================================
class AppConstants {
  // Storage Keys
  static const String userTokenKey = 'user_token';
  static const String userDataKey = 'user_data';
  static const String cartDataKey = 'cart_data';
  static const String favoritesKey = 'favorites';
  static const String addressesKey = 'addresses';

  // Network
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;

  // Pagination
  static const int pageSize = 20;

  // Delivery
  static const double freeDeliveryMinimum = 50000;
  static const double standardDeliveryFee = 5000;
  static const double expressDeliveryFee = 10000;
  static const int standardDeliveryTime = 30; // minutes
  static const int expressDeliveryTime = 15; // minutes

  // Images
  static const String placeholderImage = 'assets/images/placeholder_product.png';
  static const String logoImage = 'assets/images/logo.png';
  static const String emptyCartImage = 'assets/images/empty_cart.png';
  static const String noOrdersImage = 'assets/images/no_orders.png';

  // Categories
  static const Map<String, String> categoryIcons = {
    'makanan': 'assets/icons/category_makanan.png',
    'minuman': 'assets/icons/category_minuman.png',
    'snack': 'assets/icons/category_snack.png',
    'alat_tulis': 'assets/icons/category_alat_tulis.png',
    'rumah_tangga': 'assets/icons/category_rumah_tangga.png',
  };

  // Regex Patterns
  static const String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
  static const String phonePattern = r'^(\+62|62|0)8[1-9][0-9]{6,10}$';
}
