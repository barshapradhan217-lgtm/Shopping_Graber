// File: lib/screens/wishlist_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../state/app_state.dart';

class WishlistScreen extends StatelessWidget {
  final List<Product> wishlistItems;
  final void Function(Product) onRemoveFromWishlist;
  final void Function(Product) onAddToCart;

  const WishlistScreen({
    super.key,
    required this.wishlistItems,
    required this.onRemoveFromWishlist,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final items = wishlistItems;
    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                              color: const Color(0xFF6366F1).withOpacity(0.08),
                              shape: BoxShape.circle),
                          child: const Icon(Icons.favorite_border,
                              size: 72, color: Color(0xFF6366F1))),
                      const SizedBox(height: 24),
                      const Text('Your Wishlist is Empty',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A))),
                      const SizedBox(height: 8),
                      Text(
                          'Tap the heart icon on a product to add it to your wishlist.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.grey.shade500, height: 1.4)),
                    ]),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final product = items[index];
                return Container(
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade100, width: 1),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4))
                      ]),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(children: [
                      Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade100)),
                          child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(product.thumbnail,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                          Icons.broken_image_outlined)))),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(product.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15)),
                              const SizedBox(height: 4),
                              Text(product.brand,
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade500,
                                      fontWeight: FontWeight.w500)),
                              const SizedBox(height: 8),
                              Text('\$${product.price.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF6366F1),
                                      fontSize: 15)),
                            ]),
                      ),
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Color(0xFFF43F5E), size: 20),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () {
                                  onRemoveFromWishlist(product);
                                  context
                                      .read<AppState>()
                                      .toggleFavorite(product);
                                }),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              onPressed: () {
                                onAddToCart(product);
                                context.read<AppState>().addToCart(product);
                                context
                                    .read<AppState>()
                                    .toggleFavorite(product);
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(
                                            '${product.title} added to cart'),
                                        duration: const Duration(seconds: 2)));
                              },
                              icon:
                                  const Icon(Icons.add_shopping_cart, size: 16),
                              label: const Text('Add'),
                              style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  textStyle: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ]),
                    ]),
                  ),
                );
              },
            ),
    );
  }
}
