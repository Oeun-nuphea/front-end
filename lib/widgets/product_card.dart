import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/products.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // We listen to the FavoriteProvider to rebuild when a heart is clicked
    final favProvider = Provider.of<FavoriteProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    // Check if THIS specific product is in the user's favorites list
    final bool isProductFavorited = favProvider.isFavorite(product);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. IMAGE CONTAINER
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F2F2),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Image.network(
                      product.image,
                      fit: BoxFit.contain,
                      height: 160,
                      // Handle potential web image errors
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.broken_image,
                        size: 50,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),

              // Floating Favorite Circle
              Positioned(
                top: 12,
                right: 12,
                child: GestureDetector(
                  onTap: () => favProvider.toggleFavorite(product),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white.withOpacity(0.9),
                    child: Icon(
                      // UPDATED: Use the provider's state, not the model's state
                      isProductFavorited
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: isProductFavorited ? Colors.red : Colors.black,
                      size: 18,
                    ),
                  ),
                ),
              ),

              // Floating Add Button
              Positioned(
                bottom: -8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    cartProvider.addToCart(product);
                    // Flushbar
                    Flushbar(
                      message: "${product.title} added to cart",
                      duration: const Duration(seconds: 1),
                      margin: const EdgeInsets.all(8),
                      borderRadius: BorderRadius.circular(10),
                      flushbarPosition: FlushbarPosition.TOP,
                      animationDuration: const Duration(milliseconds: 500),
                    )..show(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF4F425),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.add, color: Colors.black, size: 20),
                  ),
                ),
              ),
            ],
          ),

          // 2. TEXT DETAILS
          Padding(
            padding: const EdgeInsets.only(top: 16, left: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
