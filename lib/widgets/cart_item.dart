import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:another_flushbar/flushbar.dart';

class CartItemWidget extends StatelessWidget {
  final String title;
  final double price;
  final String image;
  final int quantity;
  final String docId;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  const CartItemWidget({
    super.key,
    required this.title,
    required this.price,
    required this.image,
    required this.quantity,
    required this.docId,
    required this.onIncrease,
    required this.onDecrease,
  });

  // --- CONFIRMATION DIALOG FUNCTION ---
  Future<void> _showDeleteDialog(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Remove from Bag?", 
          style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
        content: Text("Are you sure you want to remove '$title' from your cart?",
          style: const TextStyle(color: Color(0xFF64748B))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Keep it", style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              Navigator.pop(context); // Close dialog
              await FirebaseFirestore.instance.collection('carts').doc(docId).delete();
              
              if (context.mounted) {
                Flushbar(
                  message: "Item removed",
                  duration: const Duration(seconds: 2),
                  borderRadius: BorderRadius.circular(12),
                  margin: const EdgeInsets.all(15),
                  backgroundColor: const Color(0xFF0F172A),
                  flushbarPosition: FlushbarPosition.TOP,
                  animationDuration: const Duration(milliseconds: 500),
                ).show(context);
              }
            },
            child: const Text("Remove", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.network(image, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const Text(
                        "Artisanal Collection",
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '\$${price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(indent: 20, endIndent: 20, height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 1. FIXED: Now triggers the confirmation dialog instead of instant delete
                IconButton(
                  onPressed: () => _showDeleteDialog(context),
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                ),

                // --- QUANTITY CONTROLS ---
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F8F5),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        // 2. FIXED: If quantity is 1, minus triggers the delete dialog
                        onPressed: quantity > 1 ? onDecrease : () => _showDeleteDialog(context),
                        icon: Icon(
                          Icons.remove_circle_outline,
                          size: 20,
                          color: const Color(0xFF0F172A), 
                        ),
                      ),
                      Text(
                        '$quantity',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      IconButton(
                        onPressed: onIncrease,
                        icon: const Icon(
                          Icons.add_circle_outline,
                          size: 20,
                          color: Color(0xFF0F172A),
                        ),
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
}