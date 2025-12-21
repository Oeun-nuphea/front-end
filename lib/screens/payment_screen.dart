import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Add this for QueryDocumentSnapshot
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../widgets/khqr_view.dart';
import '../providers/cart_provider.dart';

class PaymentScreen extends StatelessWidget {
  final double totalAmount;
  // CHANGE 1: Use List<QueryDocumentSnapshot> to match CheckoutScreen
  final List<QueryDocumentSnapshot> cartDocs; 

  const PaymentScreen({
    super.key, 
    required this.totalAmount, 
    required this.cartDocs, // Renamed from cartItems to cartDocs
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F5),
      appBar: AppBar(
        title: const Text("Payment", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            KHQRView(
              amount: totalAmount,
              acledaId: "0962469031", 
              storeName: "Scam Store",
            ),
            const SizedBox(height: 30),
            _buildInstructionCard(),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                onPressed: () => _handleConfirmPayment(context),
                child: const Text("I have paid via KHQR", 
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, color: Color(0xFF003D7C)),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              "Please scan the QR code and complete the transfer. Once done, click the button below.",
              style: TextStyle(fontSize: 13, color: Color(0xFF003D7C)),
            ),
          ),
        ],
      ),
    );
  }

  // CHANGE 2: Updated logic to save the order before clearing the cart
  void _handleConfirmPayment(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final String? uid = FirebaseAuth.instance.currentUser?.uid;

      // STEP: Save to "orders" collection so you know what they paid for!
      await FirebaseFirestore.instance.collection('orders').add({
        'userId': uid,
        'totalAmount': totalAmount,
        'status': 'Pending Verification',
        'createdAt': FieldValue.serverTimestamp(),
        'items': cartDocs.map((doc) => doc.data()).toList(),
      });

      // STEP: Clear Cart
      await Provider.of<CartProvider>(context, listen: false).clearCart();

      if (context.mounted) {
        Navigator.pop(context); // Close loading
        _showSuccessDialog(context);
      }
    } catch (e) {
      Navigator.pop(context); // Close loading
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Order Placed!"),
        content: const Text("We will verify your payment soon."),
        actions: [
          TextButton(
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
            child: const Text("Awesome", style: TextStyle(color: Colors.black)),
          )
        ],
      ),
    );
  }
}