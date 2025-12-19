import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/products.dart';

class CartService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<void> addToCart(Product product) async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Check if item already exists in this user's cloud cart
    final existingItems = await _db
        .collection('carts')
        .where('userId', isEqualTo: user.uid)
        .where('productId', isEqualTo: product.id)
        .get();

    if (existingItems.docs.isNotEmpty) {
      // If it exists, increment quantity
      await _db.collection('carts').doc(existingItems.docs.first.id).update({
        'quantity': FieldValue.increment(1),
      });
    } else {
      // If new, add document
      await _db.collection('carts').add({
        'userId': user.uid,
        'title': product.title,
        'price': product.price,
        'image': product.image,
        'productId': product.id,
        'quantity': 1,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> removeFromCart(String docId) async {
    await _db.collection('carts').doc(docId).delete();
  }
}