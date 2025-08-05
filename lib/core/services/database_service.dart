// ================================
// lib/core/services/database_service.dart
// ================================
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DatabaseService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Products Methods
  Future<List<Map<String, dynamic>>> getProducts({
    int page = 1,
    int limit = 20,
    String? category,
    String? search,
  }) async {
    try {
      DatabaseReference ref = _database.ref('products');

      // Get data
      final snapshot = await ref.get();

      if (!snapshot.exists) return [];

      final data = Map<String, dynamic>.from(snapshot.value as Map);
      List<Map<String, dynamic>> products = [];

      data.forEach((key, value) {
        final product = Map<String, dynamic>.from(value);
        product['id'] = key;

        // Filter active products
        if (product['is_active'] == true) {
          // Filter by category
          if (category == null || product['category_id'] == category) {
            // Filter by search
            if (search == null ||
                product['name'].toString().toLowerCase().contains(search.toLowerCase())) {
              products.add(product);
            }
          }
        }
      });

      // Simple pagination
      final startIndex = (page - 1) * limit;
      final endIndex = startIndex + limit;

      if (startIndex >= products.length) return [];

      return products.sublist(
          startIndex,
          endIndex > products.length ? products.length : endIndex
      );
    } catch (e) {
      throw 'Error getting products: ${e.toString()}';
    }
  }

  Future<Map<String, dynamic>?> getProductDetail(String productId) async {
    try {
      final snapshot = await _database.ref('products/$productId').get();

      if (!snapshot.exists) return null;

      final product = Map<String, dynamic>.from(snapshot.value as Map);
      product['id'] = productId;

      return product;
    } catch (e) {
      throw 'Error getting product detail: ${e.toString()}';
    }
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      final snapshot = await _database.ref('categories').get();

      if (!snapshot.exists) return [];

      final data = Map<String, dynamic>.from(snapshot.value as Map);
      List<Map<String, dynamic>> categories = [];

      data.forEach((key, value) {
        final category = Map<String, dynamic>.from(value);
        category['id'] = key;

        if (category['is_active'] == true) {
          categories.add(category);
        }
      });

      // Sort by sort_order
      categories.sort((a, b) => (a['sort_order'] ?? 0).compareTo(b['sort_order'] ?? 0));

      return categories;
    } catch (e) {
      throw 'Error getting categories: ${e.toString()}';
    }
  }

  // Orders Methods
  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> orderData) async {
    try {
      final user = currentUser;
      if (user == null) throw 'User not authenticated';

      // Generate order number
      final orderNumber = 'ORD-${DateTime.now().millisecondsSinceEpoch}';

      final order = {
        ...orderData,
        'order_number': orderNumber,
        'user_id': user.uid,
        'status': 'pending',
        'payment_status': 'pending',
        'created_at': ServerValue.timestamp,
        'updated_at': ServerValue.timestamp,
      };

      // Push to database
      final orderRef = _database.ref('orders').push();
      await orderRef.set(order);

      // Get the created order
      final snapshot = await orderRef.get();
      final createdOrder = Map<String, dynamic>.from(snapshot.value as Map);
      createdOrder['id'] = orderRef.key;

      return createdOrder;
    } catch (e) {
      throw 'Error creating order: ${e.toString()}';
    }
  }

  Future<List<Map<String, dynamic>>> getOrders({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final user = currentUser;
      if (user == null) throw 'User not authenticated';

      final snapshot = await _database
          .ref('orders')
          .orderByChild('user_id')
          .equalTo(user.uid)
          .get();

      if (!snapshot.exists) return [];

      final data = Map<String, dynamic>.from(snapshot.value as Map);
      List<Map<String, dynamic>> orders = [];

      data.forEach((key, value) {
        final order = Map<String, dynamic>.from(value);
        order['id'] = key;
        orders.add(order);
      });

      // Sort by created_at descending
      orders.sort((a, b) => (b['created_at'] ?? 0).compareTo(a['created_at'] ?? 0));

      // Simple pagination
      final startIndex = (page - 1) * limit;
      final endIndex = startIndex + limit;

      if (startIndex >= orders.length) return [];

      return orders.sublist(
          startIndex,
          endIndex > orders.length ? orders.length : endIndex
      );
    } catch (e) {
      throw 'Error getting orders: ${e.toString()}';
    }
  }

  Future<Map<String, dynamic>?> getOrderDetail(String orderId) async {
    try {
      final user = currentUser;
      if (user == null) throw 'User not authenticated';

      final snapshot = await _database.ref('orders/$orderId').get();

      if (!snapshot.exists) return null;

      final order = Map<String, dynamic>.from(snapshot.value as Map);

      // Check if user owns this order
      if (order['user_id'] != user.uid) {
        throw 'Access denied';
      }

      order['id'] = orderId;
      return order;
    } catch (e) {
      throw 'Error getting order detail: ${e.toString()}';
    }
  }

  Future<Map<String, dynamic>?> trackOrder(String orderId) async {
    try {
      return await getOrderDetail(orderId);
    } catch (e) {
      throw 'Error tracking order: ${e.toString()}';
    }
  }

  // Profile Methods
  Future<Map<String, dynamic>?> getProfile() async {
    try {
      final user = currentUser;
      if (user == null) throw 'User not authenticated';

      final snapshot = await _database.ref('users/${user.uid}').get();

      if (!snapshot.exists) return null;

      final profile = Map<String, dynamic>.from(snapshot.value as Map);
      profile['id'] = user.uid;

      return profile;
    } catch (e) {
      throw 'Error getting profile: ${e.toString()}';
    }
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> profileData) async {
    try {
      final user = currentUser;
      if (user == null) throw 'User not authenticated';

      final updateData = {
        ...profileData,
        'updated_at': ServerValue.timestamp,
      };

      await _database.ref('users/${user.uid}').update(updateData);

      // Get updated profile
      final updated = await getProfile();
      return updated ?? {};
    } catch (e) {
      throw 'Error updating profile: ${e.toString()}';
    }
  }

  // Banners & Promos
  Future<List<Map<String, dynamic>>> getBanners() async {
    try {
      final snapshot = await _database.ref('banners').get();

      if (!snapshot.exists) return [];

      final data = Map<String, dynamic>.from(snapshot.value as Map);
      List<Map<String, dynamic>> banners = [];

      final now = DateTime.now().millisecondsSinceEpoch;

      data.forEach((key, value) {
        final banner = Map<String, dynamic>.from(value);
        banner['id'] = key;

        // Filter active banners within date range
        if (banner['is_active'] == true) {
          final startDate = banner['start_date'] ?? 0;
          final endDate = banner['end_date'] ?? now;

          if (now >= startDate && now <= endDate) {
            banners.add(banner);
          }
        }
      });

      // Sort by sort_order
      banners.sort((a, b) => (a['sort_order'] ?? 0).compareTo(b['sort_order'] ?? 0));

      return banners;
    } catch (e) {
      throw 'Error getting banners: ${e.toString()}';
    }
  }

  Future<List<Map<String, dynamic>>> getPromos() async {
    try {
      final snapshot = await _database.ref('promos').get();

      if (!snapshot.exists) return [];

      final data = Map<String, dynamic>.from(snapshot.value as Map);
      List<Map<String, dynamic>> promos = [];

      final now = DateTime.now().millisecondsSinceEpoch;

      data.forEach((key, value) {
        final promo = Map<String, dynamic>.from(value);
        promo['id'] = key;

        // Filter active promos within date range
        if (promo['is_active'] == true) {
          final startDate = promo['start_date'] ?? 0;
          final endDate = promo['end_date'] ?? now;

          if (now >= startDate && now <= endDate) {
            promos.add(promo);
          }
        }
      });

      return promos;
    } catch (e) {
      throw 'Error getting promos: ${e.toString()}';
    }
  }

  // Cart sync (optional)
  Future<void> saveCart(List<Map<String, dynamic>> cartItems) async {
    try {
      final user = currentUser;
      if (user == null) return;

      await _database.ref('carts/${user.uid}').set({
        'items': cartItems,
        'updated_at': ServerValue.timestamp,
      });
    } catch (e) {
      print('Error saving cart: ${e.toString()}');
    }
  }

  Future<List<Map<String, dynamic>>> getCart() async {
    try {
      final user = currentUser;
      if (user == null) return [];

      final snapshot = await _database.ref('carts/${user.uid}').get();

      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        final items = data['items'] as List?;
        if (items != null) {
          return List<Map<String, dynamic>>.from(items);
        }
      }

      return [];
    } catch (e) {
      print('Error getting cart: ${e.toString()}');
      return [];
    }
  }
}