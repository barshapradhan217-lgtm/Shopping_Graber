// File: lib/screens/product_details_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../state/app_state.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;
  final VoidCallback? onAddToCart;

  const ProductDetailsScreen({
    super.key,
    required this.product,
    this.onAddToCart,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final appState = context.watch<AppState>();
    final bool isFavorite = appState.isFavorited(product.id);
    final discount = product.discountPercentage;
    final double originalPrice = (discount >= 100 || discount <= 0)
        ? product.price
        : product.price / (1 - (discount / 100));

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 380,
                    child: PageView.builder(
                      itemCount:
                          product.images.isNotEmpty ? product.images.length : 1,
                      onPageChanged: (index) =>
                          setState(() => _currentPage = index),
                      itemBuilder: (context, index) {
                        final imageUrl = product.images.isNotEmpty
                            ? product.images[index]
                            : product.thumbnail;
                        return Hero(
                          tag: 'product-${product.id}',
                          child: Container(
                            color: Colors.grey.shade100,
                            child: Image.network(
                              imageUrl,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Center(
                                      child:
                                          Icon(Icons.broken_image, size: 64)),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if ((product.images.isNotEmpty ? product.images.length : 1) >
                      1)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          product.images.isNotEmpty ? product.images.length : 1,
                          (index) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: _currentPage == index ? 18 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: _currentPage == index
                                  ? const Color(0xFF6366F1)
                                  : Colors.grey.shade400,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                                color:
                                    const Color(0xFF6366F1).withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8)),
                            child: Text(product.category.toUpperCase(),
                                style: const TextStyle(
                                    color: Color(0xFF6366F1),
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 8),
                          Text(product.brand,
                              style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                        ]),
                        const SizedBox(height: 12),
                        Text(product.title,
                            style: const TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text('\$${product.price.toStringAsFixed(2)}',
                                style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF0F172A))),
                            const SizedBox(width: 8),
                            if (originalPrice > product.price)
                              Text('\$${originalPrice.toStringAsFixed(2)}',
                                  style: TextStyle(
                                      fontSize: 16,
                                      decoration: TextDecoration.lineThrough,
                                      color: Colors.grey.shade400)),
                            const SizedBox(width: 12),
                            if (product.discountPercentage > 0)
                              Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                      color: const Color(0xFFF43F5E),
                                      borderRadius: BorderRadius.circular(10)),
                                  child: Text(
                                      '${product.discountPercentage.round()}% OFF',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11))),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(children: [
                          Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                  color: Colors.amber.shade50,
                                  borderRadius: BorderRadius.circular(8)),
                              child: Row(children: [
                                const Icon(Icons.star_rounded,
                                    color: Colors.amber, size: 18),
                                const SizedBox(width: 4),
                                Text('${product.rating}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13))
                              ])),
                          const SizedBox(width: 8),
                          Text('(124 Reviews)',
                              style: TextStyle(
                                  color: Colors.grey.shade500, fontSize: 13)),
                          const Spacer(),
                          Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                  color: product.stock > 0
                                      ? Colors.green.shade50
                                      : Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(8)),
                              child: Text(
                                  product.stock > 0
                                      ? 'In Stock (${product.stock})'
                                      : 'Out of Stock',
                                  style: TextStyle(
                                      color: product.stock > 0
                                          ? Colors.green.shade700
                                          : Colors.red.shade700,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12))),
                        ]),
                        const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20.0),
                            child:
                                Divider(height: 1, color: Color(0xFFE2E8F0))),
                        const Text('Description',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A))),
                        const SizedBox(height: 8),
                        Text(product.description,
                            style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                                height: 1.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
              top: 40,
              left: 16,
              child: CircleAvatar(
                  backgroundColor: Colors.white.withOpacity(0.9),
                  foregroundColor: const Color(0xFF0F172A),
                  radius: 20,
                  child: IconButton(
                      icon: const Icon(Icons.arrow_back, size: 20),
                      onPressed: () => Navigator.pop(context)))),
          Positioned(
            top: 40,
            right: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white.withOpacity(0.9),
              radius: 20,
              child: IconButton(
                icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite
                        ? const Color(0xFFF43F5E)
                        : const Color(0xFF0F172A),
                    size: 20),
                onPressed: () {
                  appState.toggleFavorite(product);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(appState.isFavorited(product.id)
                          ? '${product.title} added to wishlist'
                          : '${product.title} removed from wishlist'),
                      duration: const Duration(seconds: 2)));
                  setState(() {});
                },
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 20,
                        offset: const Offset(0, -4))
                  ]),
              child: Row(
                children: [
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Total Price',
                            style: TextStyle(
                                color: Colors.grey.shade500, fontSize: 12)),
                        Text('\$${product.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A)))
                      ]),
                  const SizedBox(width: 24),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        widget.onAddToCart?.call();
                        context.read<AppState>().addToCart(product);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text('${product.title} added to cart'),
                            duration: const Duration(seconds: 2)));
                      },
                      icon: const Icon(Icons.shopping_bag_outlined, size: 20),
                      label: const Text('Add to Cart'),
                      style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
