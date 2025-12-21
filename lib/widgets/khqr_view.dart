import 'package:flutter/material.dart';

class KHQRView extends StatelessWidget {
  final double amount;
  final String storeName;
  final double width;

  const KHQRView({
    super.key,
    required this.amount,
    required this.storeName,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    final double height = width * (29 / 20);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: height * 0.15,
            decoration: const BoxDecoration(
              color: Color(0xFFE1232E),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: const Center(
              child: Text(
                "KHQR Payment",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            storeName,
            style: TextStyle(fontSize: 16, color: Colors.grey[700]),
          ),
          const SizedBox(height: 5),
          Text(
            "\$${amount.toStringAsFixed(2)}",
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Color(0xFFE1232E),
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade200),
              borderRadius: BorderRadius.circular(12),
            ),
            child: // Change this line in your khqr_view.dart
            Image.asset(
              'qr.png', // If your pubspec.yaml says "assets/qr.png", use this.
              // If it still fails with 404, try just 'qr.png'
              width: width * 0.65,
              height: width * 0.65,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.broken_image, size: 50),
            ),
          ),
          const Spacer(),
          const Text(
            "Please enter amount manually in your bank app",
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
