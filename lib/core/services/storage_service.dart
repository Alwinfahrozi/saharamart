// ================================
// lib/core/services/storage_service.dart
// ================================
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';

class StorageService {
  SharedPreferences? _prefs;
  Box? _box;

  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      await Hive.initFlutter();
      _box = await Hive.openBox('saharamart_box');
    } catch (e) {
      print('Error initializing StorageService: $e');
    }
  }

  // Check if initialized
  bool get isInitialized => _prefs != null && _box != null;

  // Token Management
  Future<void> saveToken(String token) async {
    if (_prefs == null) await init();
    await _prefs!.setString(AppConstants.userTokenKey, token);
  }

  String? getToken() {
    if (_prefs == null) {
      print('StorageService not initialized yet');
      return null;
    }
    return _prefs!.getString(AppConstants.userTokenKey);
  }

  Future<void> removeToken() async {
    if (_prefs == null) await init();
    await _prefs!.remove(AppConstants.userTokenKey);
  }

  // User Data
  Future<void> saveUserData(Map<String, dynamic> userData) async {
    if (_prefs == null) await init();
    await _prefs!.setString(AppConstants.userDataKey, jsonEncode(userData));
  }

  Map<String, dynamic>? getUserData() {
    if (_prefs == null) return null;
    final data = _prefs!.getString(AppConstants.userDataKey);
    if (data != null) {
      return jsonDecode(data);
    }
    return null;
  }

  Future<void> removeUserData() async {
    if (_prefs == null) await init();
    await _prefs!.remove(AppConstants.userDataKey);
  }

  // Cart Data (using Hive for better performance)
  Future<void> saveCartData(List<Map<String, dynamic>> cartData) async {
    if (_box == null) await init();
    await _box!.put(AppConstants.cartDataKey, cartData);
  }

  List<Map<String, dynamic>> getCartData() {
    if (_box == null) return [];
    final data = _box!.get(AppConstants.cartDataKey);
    if (data != null) {
      return List<Map<String, dynamic>>.from(data);
    }
    return [];
  }

  Future<void> clearCartData() async {
    if (_box == null) await init();
    await _box!.delete(AppConstants.cartDataKey);
  }

  // Favorites
  Future<void> saveFavorites(List<String> favorites) async {
    if (_box == null) await init();
    await _box!.put(AppConstants.favoritesKey, favorites);
  }

  List<String> getFavorites() {
    if (_box == null) return [];
    final data = _box!.get(AppConstants.favoritesKey);
    if (data != null) {
      return List<String>.from(data);
    }
    return [];
  }

  // Clear All Data
  Future<void> clearAllData() async {
    if (_prefs == null || _box == null) await init();
    await _prefs!.clear();
    await _box!.clear();
  }
}