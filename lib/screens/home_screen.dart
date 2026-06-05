import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce/models/product_model.dart';
import '../state/app_state.dart';
import 'product_details_screen.dart';
import 'cart_screen.dart';
import 'login_screen.dart';
import 'wishlist_screen.dart';
import 'account_screen.dart';
import '../utils/shared_pref_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'All',
    'Beauty',
    'Fragrances',
    'Furniture',
    'Groceries'
  ];

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final products = appState.products;
    final isLoading = appState.isLoading;
    final error = appState.error;
    final favorites = appState.favoriteIds;
    final cartCount = appState.totalCartItems;
    final filtered = products.where((product) {
      final matchesSearch =
          product.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              product.brand.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == 'All' ||
          product.category.toLowerCase() == _selectedCategory.toLowerCase();
      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.shopping_bag, color: Color(0xFF6366F1)),
            SizedBox(width: 8),
            Text(
              'Graber',
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w900,
                fontSize: 22,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
        actions: [
          // Wishlist icon + badge
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.favorite_border,
                    size: 26, color: Color(0xFFE91E63)),
                onPressed: () {
                  final wishlistProducts = appState.favoriteProducts;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WishlistScreen(
                        wishlistItems: wishlistProducts,
                        onRemoveFromWishlist: (product) {
                          appState.toggleFavorite(product);
                        },
                        onAddToCart: (product) {
                          appState.addToCart(product);
                        },
                      ),
                    ),
                  );
                },
              ),
              if (favorites.isNotEmpty)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF43F5E),
                      shape: BoxShape.circle,
                    ),
                    constraints:
                        const BoxConstraints(minWidth: 18, minHeight: 18),
                    child: Text(
                      '${favorites.length}',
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
          ),

          // Cart icon + badge
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_bag_outlined,
                    size: 26, color: Color(0xFF673AB7)),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CartScreen(
                        cartItems: appState.cartProducts,
                        onOrderPlaced: () {
                          appState.clearCart();
                        },
                        onUpdate: () {
                          // provider will notify automatically
                        },
                      ),
                    ),
                  );
                },
              ),
              if (cartCount > 0)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF43F5E),
                      shape: BoxShape.circle,
                    ),
                    constraints:
                        const BoxConstraints(minWidth: 18, minHeight: 18),
                    child: Text(
                      '$cartCount',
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
          ),

          // Account icon
          IconButton(
            icon: const Icon(Icons.person_outline, size: 24),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AccountScreen()),
              );
            },
          ),

          IconButton(
            icon: const Icon(Icons.logout_rounded, size: 24),
            onPressed: () async {
              await SharedPrefHelper.clearSession();
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),

      // Use a Stack so we can place a "mesh-like" gradient background behind the page content.
      // The mesh effect is simulated with several overlapping blurred gradient blobs.
      body: Stack(
        children: [
          // Background layer: gradient blobs positioned to create a mesh-like effect
          Positioned.fill(
            child: Container(
              color: const Color(0xFFF8FAFC), // base background color
              child: Stack(
                children: [
                  // Top-left soft blob
                  const Positioned(
                    left: -80,
                    top: -120,
                    child: _GradientBlob(
                      width: 360,
                      height: 360,
                      colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                      blurSigma: 80,
                      opacity: 0.18,
                    ),
                  ),
                  // Center-right warm blob
                  const Positioned(
                    right: -60,
                    top: 40,
                    child: _GradientBlob(
                      width: 420,
                      height: 420,
                      colors: [Color(0xFFF43F5E), Color(0xFFFFB4A2)],
                      blurSigma: 100,
                      opacity: 0.12,
                    ),
                  ),
                  // Bottom-left teal blob
                  const Positioned(
                    left: -40,
                    bottom: -100,
                    child: _GradientBlob(
                      width: 380,
                      height: 380,
                      colors: [Color(0xFF06B6D4), Color(0xFF60A5FA)],
                      blurSigma: 90,
                      opacity: 0.10,
                    ),
                  ),
                  // Subtle center overlay to blend
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withOpacity(0.0),
                            Colors.white.withOpacity(0.02),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Foreground: actual page content
          isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation(Color(0xFF6366F1))))
              : error.isNotEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline,
                                size: 60, color: Colors.redAccent),
                            const SizedBox(height: 16),
                            Text(error,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 16, color: Colors.redAccent)),
                            const SizedBox(height: 16),
                            ElevatedButton(
                                onPressed: () =>
                                    context.read<AppState>().refreshProducts(),
                                child: const Text('Try Again')),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Greeting
                        Padding(
                          padding:
                              const EdgeInsets.fromLTRB(18.0, 16.0, 18.0, 4.0),
                          child: FutureBuilder<Map<String, String?>>(
                            future: SharedPrefHelper.getUser(),
                            builder: (context, snapshot) {
                              final name = snapshot.data?['name'] ?? 'Guest';
                              return Text('Hello, $name 👋',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey.shade600));
                            },
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 18.0),
                          child: Text('Find your style',
                              style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.5)),
                        ),
                        const SizedBox(height: 16),

                        // Search (compact, non-filled style)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18.0),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (val) =>
                                setState(() => _searchQuery = val),
                            style: const TextStyle(fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Search products, brands...',
                              prefixIcon: const Icon(Icons.search, size: 22),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, size: 20),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                    )
                                  : const Icon(Icons.tune_outlined, size: 20),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 12),
                              filled: false,
                              fillColor: Colors.transparent,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                    color: Colors.grey.shade300, width: 1),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                    color: Colors.grey.shade300, width: 1),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                    color: Color(0xFF6366F1), width: 1.5),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Categories
                        SizedBox(
                          height: 42,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            itemCount: _categories.length,
                            itemBuilder: (context, index) {
                              final category = _categories[index];
                              final isSelected = _selectedCategory == category;
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: ChoiceChip(
                                  label: Text(category),
                                  selected: isSelected,
                                  onSelected: (selected) => setState(
                                      () => _selectedCategory = category),
                                  labelStyle: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.grey.shade700,
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.normal),
                                  backgroundColor: Colors.white,
                                  selectedColor: const Color(0xFF6366F1),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                      side: BorderSide(
                                          color: isSelected
                                              ? Colors.transparent
                                              : Colors.grey.shade300)),
                                  showCheckmark: false,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Product Grid
                        Expanded(
                          child: filtered.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.inventory_2_outlined,
                                          size: 64,
                                          color: Colors.grey.shade400),
                                      const SizedBox(height: 16),
                                      Text('No products found',
                                          style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.grey.shade600)),
                                      const SizedBox(height: 6),
                                      Text('Try adjusting your search filters.',
                                          style: TextStyle(
                                              color: Colors.grey.shade500)),
                                    ],
                                  ),
                                )
                              : GridView.builder(
                                  padding:
                                      const EdgeInsets.fromLTRB(14, 0, 14, 16),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                          childAspectRatio: 0.68,
                                          crossAxisSpacing: 12,
                                          mainAxisSpacing: 12),
                                  itemCount: filtered.length,
                                  itemBuilder: (context, index) {
                                    final product = filtered[index];
                                    final isFavorited =
                                        appState.isFavorited(product.id);
                                    final discount = product.discountPercentage;
                                    final double originalPrice =
                                        (discount >= 100 || discount <= 0)
                                            ? product.price
                                            : product.price /
                                                (1 - (discount / 100));

                                    return GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    ProductDetailsScreen(
                                                      product: product,
                                                      onAddToCart: () =>
                                                          appState.addToCart(
                                                              product),
                                                    )));
                                      },
                                      child: Card(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Stack(
                                                children: [
                                                  Positioned.fill(
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          const BorderRadius
                                                              .vertical(
                                                              top: Radius
                                                                  .circular(
                                                                      16)),
                                                      child: Image.network(
                                                          product.thumbnail,
                                                          fit: BoxFit.cover,
                                                          errorBuilder: (context,
                                                                  error,
                                                                  stackTrace) =>
                                                              Container(
                                                                  color: Colors
                                                                      .grey
                                                                      .shade100,
                                                                  child: const Icon(
                                                                      Icons
                                                                          .broken_image_outlined,
                                                                      size:
                                                                          40))),
                                                    ),
                                                  ),
                                                  if (product
                                                          .discountPercentage >
                                                      0)
                                                    Positioned(
                                                        top: 10,
                                                        left: 10,
                                                        child: Container(
                                                            padding: const EdgeInsets.symmetric(
                                                                horizontal: 8,
                                                                vertical: 4),
                                                            decoration: BoxDecoration(
                                                                color: const Color(
                                                                    0xFFF43F5E),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            8)),
                                                            child: Text(
                                                                '${product.discountPercentage.round()}% OFF',
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white,
                                                                    fontSize:
                                                                        10,
                                                                    fontWeight:
                                                                        FontWeight.bold)))),
                                                  Positioned(
                                                    top: 4,
                                                    right: 4,
                                                    child: IconButton(
                                                      icon: Icon(
                                                          isFavorited
                                                              ? Icons.favorite
                                                              : Icons
                                                                  .favorite_border,
                                                          color: isFavorited
                                                              ? const Color(
                                                                  0xFFF43F5E)
                                                              : Colors.black87,
                                                          size: 22),
                                                      style: IconButton.styleFrom(
                                                          backgroundColor:
                                                              Colors.white
                                                                  .withOpacity(
                                                                      0.9),
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(6)),
                                                      onPressed: () => appState
                                                          .toggleFavorite(
                                                              product),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.all(12.0),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(product.brand,
                                                      style: TextStyle(
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: Colors
                                                              .grey.shade500)),
                                                  const SizedBox(height: 2),
                                                  Text(product.title,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize: 14,
                                                          letterSpacing: -0.2)),
                                                  const SizedBox(height: 6),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Row(
                                                            children: [
                                                              Text(
                                                                  '\$${product.price.toStringAsFixed(2)}',
                                                                  style: const TextStyle(
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w900,
                                                                      fontSize:
                                                                          15,
                                                                      color: Color(
                                                                          0xFF0F172A))),
                                                              const SizedBox(
                                                                  width: 4),
                                                              if (originalPrice >
                                                                  product.price)
                                                                Text(
                                                                    '\$${originalPrice.toStringAsFixed(0)}',
                                                                    style: TextStyle(
                                                                        decoration:
                                                                            TextDecoration
                                                                                .lineThrough,
                                                                        color: Colors
                                                                            .grey
                                                                            .shade400,
                                                                        fontSize:
                                                                            11)),
                                                            ],
                                                          ),
                                                          const SizedBox(
                                                              height: 2),
                                                          Row(children: [
                                                            const Icon(
                                                                Icons.star,
                                                                size: 14,
                                                                color: Colors
                                                                    .amber),
                                                            const SizedBox(
                                                                width: 2),
                                                            Text(
                                                                '${product.rating}',
                                                                style: const TextStyle(
                                                                    fontSize:
                                                                        11,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold))
                                                          ]),
                                                        ],
                                                      ),
                                                      IconButton(
                                                        icon: const Icon(
                                                            Icons
                                                                .add_shopping_cart,
                                                            size: 18),
                                                        style: IconButton.styleFrom(
                                                            backgroundColor:
                                                                const Color(
                                                                        0xFF6366F1)
                                                                    .withOpacity(
                                                                        0.08),
                                                            foregroundColor:
                                                                const Color(
                                                                    0xFF6366F1),
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(8),
                                                            shape: RoundedRectangleBorder(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            10))),
                                                        onPressed: () =>
                                                            appState.addToCart(
                                                                product),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
        ],
      ),
    );
  }
}

/// A small helper widget that draws a blurred, rounded gradient "blob".
/// Used to simulate a mesh-like background by layering several blobs.
class _GradientBlob extends StatelessWidget {
  final double width;
  final double height;
  final List<Color> colors;
  final double blurSigma;
  final double opacity;

  const _GradientBlob({
    super.key,
    required this.width,
    required this.height,
    required this.colors,
    this.blurSigma = 60,
    this.opacity = 0.12,
  });

  @override
  Widget build(BuildContext context) {
    // Use a ClipOval with a blur effect via ui.ImageFilter.
    return Opacity(
      opacity: opacity,
      child: ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: colors,
              center: const Alignment(-0.2, -0.2),
              radius: 0.9,
            ),
          ),
        ),
      ),
    );
  }
}
