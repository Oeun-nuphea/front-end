import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class KHQRView extends StatelessWidget {
  final double amount;
  final String acledaId;
  final String storeName;

  const KHQRView({
    super.key,
    required this.amount,
    required this.acledaId,
    required this.storeName,
  });

  @override
  Widget build(BuildContext context) {
    // this is the universal KHQR link format that ACLEDA uses
    final String qrData =
        "https://pay.acledabank.com.kh/qr/$acledaId?amount=$amount&name=$storeName";

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFF003D7C).withOpacity(0.1)),  // Acleda Blue Tint
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)]
      ),

      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("ACLEDA KHQR",
            style: TextStyle(color: Color(0xFF003D7C), fontWeight: FontWeight.w900, fontSize: 16)),
          const SizedBox(height: 20),


          // --- THE QR CODE ---
          QrImageView(
            data: qrData,
            version: QrVersions.auto,
            size: 220.0,
            eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Color(0xFF003D7C)),
          ),

          const SizedBox(height: 20),
          Text("\$${amount.toStringAsFixed(2)}",
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          Text(storeName, style: const TextStyle(color: Colors.grey)),

          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 10),
          const Text("Scan to with any Bank",
            style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
            
          

        ],
      ),
    );
  }
}
