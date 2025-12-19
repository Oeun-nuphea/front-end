import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../screens/checkout_screen.dart';
import '../widgets/cart_item.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);

    return Scaffold(
      // 1. Updated to "background-light": #f8f8f5
      backgroundColor: const Color(0xFFF8F8F5), 
      appBar: AppBar(
        // 2. Updated text to "text-slate-900": #0f172a
        title: const Text(
          'My Cart', 
          style: TextStyle(
            color: Color(0xFF0F172A), 
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          )
        ),
        backgroundColor: Colors.transparent, // Match the clean header style
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      body: cartProvider.cartItems.isEmpty
          ? const Center(child: Text('Your cart is empty', style: TextStyle(color: Color(0xFF64748B))))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20.0),
                    itemCount: cartProvider.cartItems.length,
                    itemBuilder: (context, index) {
                      return CartItemWidget(
                        item: cartProvider.cartItems[index],
                        cartProvider: cartProvider,
                      );
                    },
                  ),
                ),
                _buildBottomCheckout(context, cartProvider),
              ],
            ),
    );
  }

  Widget _buildBottomCheckout(BuildContext context, CartProvider cartProvider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(30, 24, 30, 40), // More bottom padding for modern feel
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05), // Soft shadow-2xl style
            blurRadius: 20,
            offset: const Offset(0, -5),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 3. Updated to "text-slate-500": #64748b
              const Text(
                'Total Price', 
                style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w500)
              ),
              const SizedBox(height: 4),
              Text(
                '\$${cartProvider.totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 26, 
                  fontWeight: FontWeight.w800, // Matching the bold price style
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          // 4. Updated Checkout Button to Primary Neon Yellow
          ElevatedButton(
            onPressed: () {
              if (cartProvider.cartItems.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CheckoutScreen()),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF4F425), // Neon Yellow: #f4f425
              foregroundColor: Colors.black, // Dark text on yellow for readability
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // "rounded-2xl"
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
            ),
            child: const Text(
              'Checkout', 
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
            ),
          ),
        ],
      ),
    );
  }
}