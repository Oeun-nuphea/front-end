import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/products.dart';

class CartProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // 1. ADD TO CART / INCREASE QUANTITY
  Future<void> addToCart(Product product) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final cartRef = _db.collection('carts');
    
    final existingDoc = await cartRef
        .where('userId', isEqualTo: user.uid)
        .where('productId', isEqualTo: product.id)
        .limit(1)
        .get();

    if (existingDoc.docs.isNotEmpty) {
      final docId = existingDoc.docs.first.id;
      await cartRef.doc(docId).update({
        'quantity': FieldValue.increment(1),
      });
    } else {
      await cartRef.add({
        'userId': user.uid,
        'productId': product.id,
        'title': product.title,
        'price': product.price,
        'image': product.image,
        'quantity': 1,
        'createdAt': Timestamp.now(),
      });
    }
    notifyListeners();
  }

  // 2. UPDATE QUANTITY (Used for + and - buttons in Cart Screen)
  Future<void> updateQuantity(String docId, int newQuantity) async {
    if (newQuantity <= 0) {
      await removeFromCart(docId);
    } else {
      await _db.collection('carts').doc(docId).update({
        'quantity': newQuantity,
      });
    }
    notifyListeners();
  }

  // 3. REMOVE ITEM COMPLETELY
  Future<void> removeFromCart(String docId) async {
    await _db.collection('carts').doc(docId).delete();
    notifyListeners();
  }

  // 4. CLEAR ENTIRE CART (Call this after a successful checkout)
  Future<void> clearCart() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final batch = _db.batch();
    final snapshots = await _db
        .collection('carts')
        .where('userId', isEqualTo: user.uid)
        .get();

    for (var doc in snapshots.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
    notifyListeners();
  }
}