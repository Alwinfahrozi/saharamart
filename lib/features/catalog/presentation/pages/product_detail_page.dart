import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class Product {
  final String id;
  final String name;
  final String imageUrl;
  final double price;
  final double originalPrice;
  final String category;
  final bool isOnSale;
  final double rating;
  final String description;
  final List<String> features;
  final int stock;

  Product({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.originalPrice,
    required this.category,
    this.isOnSale = false,
    this.rating = 4.5,
    required this.description,
    required this.features,
    this.stock = 10,
  });
}

class ProductDetailPage extends StatefulWidget {
  final String productId;

  const ProductDetailPage({
    Key? key,
    required this.productId,
  }) : super(key: key);

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int quantity = 1;

  // Mock product data
  late Product product;

  @override
  void initState() {
    super.initState();
    // Mock data based on productId
    product = _getProductById(widget.productId);
  }

  Product _getProductById(String id) {
    final products = {
      '1': Product(
        id: '1',
        name: 'Apel Fuji Premium',
        imageUrl: 'https://via.placeholder.com/400x400/FF5722/white?text=Apple',
        price: 25000,
        originalPrice: 30000,
        category: 'Buah',
        isOnSale: true,
        rating: 4.8,
        description: 'Apel Fuji premium dengan rasa manis dan segar. Dipetik langsung dari kebun organik di daerah pegunungan. Kaya akan vitamin C dan serat yang baik untuk kesehatan.',
        features: [
          'Organik 100%',
          'Tanpa pestisida',
          'Rasa manis alami',
          'Kaya vitamin C',
          'Serat tinggi'
        ],
        stock: 25,
      ),
      '2': Product(
        id: '2',
        name: 'Bayam Organik',
        imageUrl: 'https://via.placeholder.com/400x400/4CAF50/white?text=Spinach',
        price: 15000,
        originalPrice: 15000,
        category: 'Sayuran',
        rating: 4.5,
        description: 'Bayam organik segar yang ditanam tanpa pestisida. Kaya akan zat besi, vitamin A, dan folat yang baik untuk kesehatan darah dan mata.',
        features: [
          'Organik bersertifikat',
          'Kaya zat besi',
          'Vitamin A tinggi',
          'Tanpa pestisida',
          'Segar setiap hari'
        ],
        stock: 15,
      ),
      '3': Product(
        id: '3',
        name: 'Susu UHT Full Cream',
        imageUrl: 'https://via.placeholder.com/400x400/2196F3/white?text=Milk',
        price: 12000,
        originalPrice: 15000,
        category: 'Susu',
        isOnSale: true,
        rating: 4.6,
        description: 'Susu UHT full cream dengan kandungan protein tinggi. Diolah dengan teknologi modern untuk menjaga kualitas dan nutrisi susu.',
        features: [
          'Protein tinggi',
          'Calcium enriched',
          'Vitamin D',
          'Tahan lama',
          'Kemasan higienis'
        ],
        stock: 30,
      ),
      '4': Product(
        id: '4',
        name: 'Daging Sapi Premium',
        imageUrl: 'https://via.placeholder.com/400x400/795548/white?text=Beef',
        price: 120000,
        originalPrice: 120000,
        category: 'Daging',
        rating: 4.9,
        description: 'Daging sapi premium grade A dengan kualitas terbaik. Diambil dari sapi pilihan yang diternakkan secara sehat dan alami.',
        features: [
          'Grade A Premium',
          'Sapi pilihan',
          'Protein tinggi',
          'Rendah lemak',
          'Segar setiap hari'
        ],
        stock: 8,
      ),
    };

    return products[id] ?? Product(
      id: id,
      name: 'Produk tidak ditemukan',
      imageUrl: 'https://via.placeholder.com/400x400/grey/white?text=Not+Found',
      price: 0,
      originalPrice: 0,
      category: '',
      description: 'Produk yang Anda cari tidak ditemukan.',
      features: [],
      stock: 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Ditambahkan ke wishlist!')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fitur share akan segera tersedia!')),
              );
            },
          ),
        ],
      ),
      body: product.stock == 0
          ? _buildNotFoundState()
          : _buildProductDetail(),
      bottomNavigationBar: product.stock == 0
          ? null
          : _buildBottomActions(),
    );
  }

  Widget _buildNotFoundState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 100,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 24),
          Text(
            'Produk Tidak Ditemukan',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Produk yang Anda cari tidak tersedia',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => context.go('/catalog'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
            ),
            child: const Text('Lihat Katalog'),
          ),
        ],
      ),
    );
  }

  Widget _buildProductDetail() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          _buildProductImage(),

          // Product Info
          _buildProductInfo(),

          // Quantity Selector
          _buildQuantitySelector(),

          // Product Description
          _buildProductDescription(),

          // Product Features
          _buildProductFeatures(),

          // Reviews Section (Mock)
          _buildReviewsSection(),

          const SizedBox(height: 100), // Space for bottom navigation
        ],
      ),
    );
  }

  Widget _buildProductImage() {
    return Container(
      height: 300,
      width: double.infinity,
      color: Colors.grey[100],
      child: Stack(
        children: [
          Image.network(
            product.imageUrl,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey[200],
                child: const Center(
                  child: Icon(
                    Icons.image_not_supported,
                    size: 50,
                    color: Colors.grey,
                  ),
                ),
              );
            },
          ),
          if (product.isOnSale)
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'DISKON ${(((product.originalPrice - product.price) / product.originalPrice) * 100).round()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProductInfo() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.name,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  product.category,
                  style: const TextStyle(
                    color: Color(0xFF4CAF50),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${product.rating}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    ' (${(product.rating * 127).round()} reviews)',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'Rp ${product.price.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4CAF50),
                ),
              ),
              if (product.isOnSale) ...[
                const SizedBox(width: 12),
                Text(
                  'Rp ${product.originalPrice.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 16,
                    decoration: TextDecoration.lineThrough,
                    color: Colors.grey,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.inventory,
                size: 16,
                color: Colors.grey[600],
              ),
              const SizedBox(width: 4),
              Text(
                'Stok: ${product.stock} tersedia',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuantitySelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            'Jumlah:',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(width: 16),
          Row(
            children: [
              IconButton(
                onPressed: quantity > 1
                    ? () {
                  setState(() {
                    quantity--;
                  });
                }
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
                color: quantity > 1 ? const Color(0xFF4CAF50) : Colors.grey,
              ),
              Container(
                width: 60,
                height: 40,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    '$quantity',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: quantity < product.stock
                    ? () {
                  setState(() {
                    quantity++;
                  });
                }
                    : null,
                icon: const Icon(Icons.add_circle_outline),
                color: quantity < product.stock ? const Color(0xFF4CAF50) : Colors.grey,
              ),
            ],
          ),
          const Spacer(),
          Text(
            'Total: Rp ${(product.price * quantity).toStringAsFixed(0)}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4CAF50),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductDescription() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Deskripsi Produk',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product.description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductFeatures() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Keunggulan Produk',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...product.features.map((feature) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF4CAF50),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  feature,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildReviewsSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ulasan Pembeli',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fitur ulasan akan segera tersedia!')),
                  );
                },
                child: const Text('Lihat Semua'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 16,
                        backgroundColor: Color(0xFF4CAF50),
                        child: Text(
                          'A',
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Ahmad S.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: List.generate(5, (index) => Icon(
                          Icons.star,
                          size: 14,
                          color: index < 5 ? Colors.amber : Colors.grey[300],
                        )),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Produk sangat segar dan berkualitas. Pengiriman juga cepat. Recommended!',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _addToCart(),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF4CAF50)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.add_shopping_cart, color: Color(0xFF4CAF50)),
              label: const Text(
                'Tambah ke Keranjang',
                style: TextStyle(color: Color(0xFF4CAF50)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _buyNow(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.payment),
              label: const Text('Beli Sekarang'),
            ),
          ),
        ],
      ),
    );
  }

  void _addToCart() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} (${quantity}x) ditambahkan ke keranjang!'),
        action: SnackBarAction(
          label: 'Lihat Keranjang',
          onPressed: () => context.go('/cart'),
        ),
      ),
    );
  }

  void _buyNow() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Beli Sekarang'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Produk: ${product.name}'),
              Text('Jumlah: ${quantity}x'),
              Text('Total: Rp ${(product.price * quantity).toStringAsFixed(0)}'),
              const SizedBox(height: 12),
              const Text('Fitur checkout akan segera tersedia!'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tutup'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Pesanan akan diproses segera!')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
              ),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}