import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/products.dart';
import '../providers/favorite_provider.dart';
import '../providers/cart_provider.dart'; // for add cart in home
import 'package:another_flushbar/flushbar.dart';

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
      child: Card(
        margin: const EdgeInsets.all(8),
        elevation: 4,
        shadowColor: Colors.grey.withOpacity(0.5),
        child: SizedBox(
          height: 250, // set fixed height for example
          child: Stack(
            children: [
              // Main content column
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Stack(
                      children: [
                        Image.network(
                          product.image,
                          height: 100,
                          fit: BoxFit.contain,
                          width: double.infinity,
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: IconButton(
                            icon: Icon(
                              product.isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: product.isFavorite
                                  ? Colors.red
                                  : Colors.grey,
                            ),
                            onPressed: () {
                              favProvider.toggleFavorite(product);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    // leave extra space to push the button to the bottom
                    const SizedBox(height: 48),
                  ],
                ),
              ),

              // Positioned button 8px from bottom
              // Positioned button 8px from bottom (Updated to match design)
              Positioned(
                bottom: 12, // Adjusted for card layout
                left: 12,
                right: 12,
                child: Container(
                  height: 45, // Slightly shorter for the card
                  decoration: BoxDecoration(
                    // The specific orange gradient from your image
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF57F20), Color(0xFFF06505)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    // The colored glow shadow
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFF06505).withOpacity(0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        cartProvider.addToCart(product);
                        Flushbar(
                          message: '${product.title} added to cart',
                          duration: const Duration(seconds: 2),
                          flushbarPosition: FlushbarPosition.TOP,
                          backgroundColor: Colors.green.shade700,
                          margin: const EdgeInsets.all(8),
                          borderRadius: BorderRadius.circular(8),
                        ).show(context);
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          // Using shopping_bag to match your reference image
                          Icon(
                            Icons.shopping_bag,
                            color: Colors.white,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Add to Cart',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14, // Scaled for card size
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
