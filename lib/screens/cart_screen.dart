import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/cart_item.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F5),
      appBar: AppBar(
        title: const Text('My Cart', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold) ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('carts')
            .where('userId', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Your cart is empty', style: TextStyle(color: Color(0xFF64748B))));
          }

          final cartDocs = snapshot.data!.docs;

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(20.0),
                  itemCount: cartDocs.length,
                  itemBuilder: (context, index) {
                    final doc = cartDocs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    
                    return CartItemWidget(
                      title: data['title'] ?? '',
                      price: (data['price'] ?? 0).toDouble(),
                      image: data['image'] ?? '',
                      quantity: data['quantity'] ?? 1,
                      docId: doc.id,
                      // --- INCREASE LOGIC ---
                      onIncrease: () {
                        FirebaseFirestore.instance
                            .collection('carts')
                            .doc(doc.id)
                            .update({'quantity': FieldValue.increment(1)});
                      },
                      // --- DECREASE LOGIC ---
                      onDecrease: () {
                        if ((data['quantity'] ?? 1) > 1) {
                          FirebaseFirestore.instance
                              .collection('carts')
                              .doc(doc.id)
                              .update({'quantity': FieldValue.increment(-1)});
                        }
                      },
                    );
                  },
                ),
              ),
              _buildBottomCheckout(context, cartDocs),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBottomCheckout(BuildContext context, List<QueryDocumentSnapshot> docs) {
    double total = 0;
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      total += (data['price'] ?? 0) * (data['quantity'] ?? 1);
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(30, 24, 30, 40),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Total Price', style: TextStyle(color: Color(0xFF64748B))),
              Text('\$${total.toStringAsFixed(2)}', 
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
            ],
          ),
          ElevatedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckoutScreen())),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF4F425),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
            ),
            child: const Text('Checkout', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}