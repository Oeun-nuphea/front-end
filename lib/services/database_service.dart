import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/products.dart'; 

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> placeOrder(Product product) async {
    // Get the current logged-in user's ID
    String? uid = _auth.currentUser?.uid;

    if (uid != null) {
      await _db.collection('orders').add({
        'userId': uid, // Linking this order to this specific user
        'title': product.title,
        'price': product.price,
        'productId': product.id,
      });
    }
  }
}