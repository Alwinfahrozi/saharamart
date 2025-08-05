import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'landing_page.dart';
import 'package:saharamart_delivery/features/catalog/presentation/pages/catalog_page.dart';
import 'package:saharamart_delivery/features/cart/presentation/pages/cart_page.dart';
import 'package:saharamart_delivery/features/orders/presentation/pages/orders_page.dart';
import 'package:saharamart_delivery/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter/services.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({Key? key}) : super(key: key);

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;

  // List of pages - using pure UI versions
  final List<Widget> _pages = [
    const LandingPage(),
    const CatalogPage(),
    const CartPage(),
    const OrdersPage(),
    const ProfilePage(),
  ];

  // Navigation items
  final List<BottomNavigationBarItem> _navigationItems = [
    const BottomNavigationBarItem(
      icon: Icon(Icons.home_outlined),
      activeIcon: Icon(Icons.home),
      label: 'Beranda',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.search_outlined),
      activeIcon: Icon(Icons.search),
      label: 'Katalog',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.shopping_cart_outlined),
      activeIcon: Icon(Icons.shopping_cart),
      label: 'Keranjang',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.receipt_long_outlined),
      activeIcon: Icon(Icons.receipt_long),
      label: 'Pesanan',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.person_outline),
      activeIcon: Icon(Icons.person),
      label: 'Profil',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF4CAF50),
        unselectedItemColor: Colors.grey[600],
        selectedFontSize: 12,
        unselectedFontSize: 12,
        elevation: 0,
        items: _navigationItems.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;

          // Add badge for cart if needed
          if (index == 2) { // Cart index
            return BottomNavigationBarItem(
              icon: _buildCartIcon(item.icon, false),
              activeIcon: _buildCartIcon(item.activeIcon!, true),
              label: item.label,
            );
          }

          return item;
        }).toList(),
      ),
    );
  }

  Widget _buildCartIcon(Widget icon, bool isActive) {
    // Mock cart item count - you can replace this with actual cart count
    const int cartItemCount = 3;

    return Stack(
      children: [
        icon,
        if (cartItemCount > 0)
          Positioned(
            right: -6,
            top: -6,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                '$cartItemCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });

    // Optional: Provide haptic feedback
    HapticFeedback.lightImpact();

    // Optional: Show snackbar for demo purposes
    if (index == _currentIndex) {
      _showPageInfo(index);
    }
  }

  void _showPageInfo(int index) {
    final pageNames = ['Beranda', 'Katalog', 'Keranjang', 'Pesanan', 'Profil'];

    // Only show for specific pages or during development
    if (index == 2 || index == 3) { // Cart or Orders
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Halaman ${pageNames[index]} - Mode Demo'),
          duration: const Duration(milliseconds: 1500),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.only(bottom: 90, left: 16, right: 16),
        ),
      );
    }
  }

  // Method to programmatically change page (can be called from other parts of the app)
  void navigateToPage(int index) {
    if (index >= 0 && index < _pages.length) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  // Method to navigate to cart specifically
  void navigateToCart() {
    navigateToPage(2);
  }

  // Method to navigate to orders specifically  
  void navigateToOrders() {
    navigateToPage(3);
  }
}