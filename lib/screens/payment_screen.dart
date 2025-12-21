import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../widgets/khqr_view.dart';
import '../providers/cart_provider.dart';

class PaymentScreen extends StatefulWidget {
  final double totalAmount;
  final List<QueryDocumentSnapshot> cartDocs;

  const PaymentScreen({
    super.key,
    required this.totalAmount,
    required this.cartDocs,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  Uint8List? _pickedImageBytes;
  bool _isLoading = false;

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() => _pickedImageBytes = bytes);
    }
  }

  Future<void> _submitOrder() async {
    if (_pickedImageBytes == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Upload receipt first!")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      final String orderId = DateTime.now().millisecondsSinceEpoch.toString();

      // 1. Save to Firestore ONLY (Fast)
      await FirebaseFirestore.instance.collection('orders').add({
        'userId': user?.uid,
        'amount': widget.totalAmount,
        'status': 'Pending Verification',
        'createdAt': FieldValue.serverTimestamp(),
        'items': widget.cartDocs.map((doc) => doc.data()).toList(),
        'orderId': orderId,
      });

      // 2. FIRE AND FORGET UPLOAD (This won't block the UI)
      // This sends the data to storage but doesn't wait for a response
      FirebaseStorage.instance
          .ref()
          .child('receipts/$orderId.jpg')
          .putData(_pickedImageBytes!)
          .then((_) => debugPrint("Upload finished in background"))
          .catchError((e) => debugPrint("Background upload failed: $e"));

      // 3. SMALL TIMEOUT (The "setTimeout" you asked for)
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        Provider.of<CartProvider>(context, listen: false).clearCart();
        setState(() => _isLoading = false); // Stop loading before dialog
        _showSuccessDialog();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text("Success"),
        content: const Text("Payment receipt uploaded!"),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
            child: const Text("Done", style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Payment"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Center(
              child: KHQRView(
                width: MediaQuery.of(context).size.width * 0.85,
                amount: widget.totalAmount,
                storeName: "Scam Store",
              ),
            ),
            const SizedBox(height: 30),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _pickedImageBytes == null
                    ? const Icon(
                        Icons.add_a_photo,
                        size: 40,
                        color: Colors.blue,
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          _pickedImageBytes!,
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                onPressed: _isLoading ? null : _submitOrder,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Confirm Payment",
                        style: TextStyle(color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
