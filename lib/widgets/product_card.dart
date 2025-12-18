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
              Positioned(
                bottom: 20,
                left: 25,
                right: 25,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        Colors.green.shade400, // solid, opaque color
                    foregroundColor: Colors.white, // text and icon color
                    elevation: 4, // button shadow
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8), // rounded corners
                    ),
                  ),
                  onPressed: () {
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
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Add to Cart'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
