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
    final favProvider = Provider.of<FavoriteProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. IMAGE CONTAINER (The Rounded Box)
          Stack(
            clipBehavior: Clip.none, // Allows the add button to pop out slightly
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F2F2), // Light matte grey
                  borderRadius: BorderRadius.circular(28), // Very round
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Image.network(
                      product.image,
                      fit: BoxFit.contain,
                      height: 160, // Adjust based on your grid height
                    ),
                  ),
                ),
              ),

              // // "New" or Discount Tag
              // if (product.isNew) // Assuming you have an isNew property
              //   Positioned(
              //     top: 12,
              //     left: 12,
              //     child: Container(
              //       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              //       decoration: BoxDecoration(
              //         color: const Color(0xFFE2F463), // Lime Green tag
              //         borderRadius: BorderRadius.circular(12),
              //       ),
              //       child: const Text(
              //         'New',
              //         style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
              //       ),
              //     ),
              //   ),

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
                      product.isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: Colors.black,
                      size: 18,
                    ),
                  ),
                ),
              ),

              // Floating Add Button (Neon Yellow)
              Positioned(
                bottom: -8, // Slightly offset from the container
                right: 8,
                child: GestureDetector(
                  onTap: () => cartProvider.addToCart(product),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF4F425), // Your Primary Neon Yellow
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))
                      ],
                    ),
                    child: const Icon(Icons.add, color: Colors.black, size: 20),
                  ),
                ),
              ),
            ],
          ),

          // 2. TEXT DETAILS (Outside the box)
          Padding(
            padding: const EdgeInsets.only(top: 16, left: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A), // text-slate-900
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF64748B), // text-slate-500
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