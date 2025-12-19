import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:another_flushbar/flushbar.dart';

class CartItemWidget extends StatelessWidget {
  final String title;
  final double price;
  final String image;
  final int quantity;
  final String docId;

  const CartItemWidget({
    super.key,
    required this.title,
    required this.price,
    required this.image,
    required this.quantity,
    required this.docId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(color: const Color(0xFFF2F2F2), borderRadius: BorderRadius.circular(20)),
                  child: Image.network(image, fit: BoxFit.contain),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                      const Text("Artisanal Collection", style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                      const SizedBox(height: 8),
                      Text('\$${price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(indent: 20, endIndent: 20),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () async {
                    await FirebaseFirestore.instance.collection('carts').doc(docId).delete();
                    if (context.mounted) {
                      Flushbar(message: "Removed from bag", duration: const Duration(seconds: 2)).show(context);
                    }
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                ),
                Text('Qty: $quantity', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}