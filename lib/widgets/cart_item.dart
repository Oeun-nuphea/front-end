import 'package:flutter/material.dart';
import 'package:another_flushbar/flushbar.dart';
import '../models/products.dart';
import '../providers/cart_provider.dart';

class CartItemWidget extends StatelessWidget {
  final Product item;
  final CartProvider cartProvider;

  const CartItemWidget({
    super.key,
    required this.item,
    required this.cartProvider,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28), // Matches the rounded-3xl style
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03), // Subtle artisanal shadow
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // TOP SECTION: Product Info
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Modern Image Container - Consistent with ProductCard
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F2), // Consistent matte grey
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Image.network(item.image, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(width: 16),
                // Text Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800, // Slate 900 feel
                          color: Color(0xFF0F172A),
                          letterSpacing: -0.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Artisanal Collection",
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '\$${item.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0F172A), // Removed Orange
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Custom thin divider
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Divider(color: const Color(0xFFF1F5F9), thickness: 1.5), // Slate 100
          ),

          // BOTTOM SECTION: Trash & Quantity
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Minimalist Delete Button
                GestureDetector(
                  onTap: () {
                    cartProvider.removeFromCart(item);
                    Flushbar(
                      message: "Removed from bag",
                      duration: const Duration(seconds: 2),
                      flushbarPosition: FlushbarPosition.TOP,
                      borderRadius: BorderRadius.circular(15),
                      margin: const EdgeInsets.all(20),
                      backgroundColor: const Color(0xFF0F172A),
                    ).show(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2), // Very soft red tint
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 20),
                  ),
                ),

                // Pill-Shaped Quantity Selector
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F8F5), // Matches screen background
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF1F5F9)),
                  ),
                  child: Row(
                    children: [
                      _buildActionBtn(
                        icon: Icons.remove,
                        onTap: () => cartProvider.decreaseQuantity(item),
                        active: item.quantity > 1,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          '${item.quantity}',
                          style: const TextStyle(
                            fontSize: 15, 
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      _buildActionBtn(
                        icon: Icons.add,
                        onTap: () => cartProvider.increaseQuantity(item),
                        active: true,
                        isPrimary: true, // This will use Neon Yellow
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn({
    required IconData icon,
    required VoidCallback onTap,
    required bool active,
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: active ? onTap : null,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          // Primary is Neon Yellow, Else is white or ghost grey
          color: isPrimary ? const Color(0xFFF4F425) : (active ? Colors.white : Colors.transparent),
          borderRadius: BorderRadius.circular(12),
          boxShadow: isPrimary
              ? [BoxShadow(color: const Color(0xFFF4F425).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))]
              : (active ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)] : null),
        ),
        child: Icon(
          icon,
          size: 16,
          color: isPrimary ? Colors.black : (active ? const Color(0xFF0F172A) : const Color(0xFFCBD5E1)),
        ),
      ),
    );
  }
}