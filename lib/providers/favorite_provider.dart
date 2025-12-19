import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/products.dart';

class FavoriteProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  List<Product> _favorites = [];
  List<Product> get favorites => _favorites;

  // 1. FETCH FAVORITES FROM FIREBASE ON LOGIN
  Future<void> fetchFavorites() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final snapshot = await _db
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .get();

      _favorites = snapshot.docs.map((doc) {
        return Product.fromFirestore(doc.data(), doc.id);
      }).toList();
      
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching favorites: $e");
    }
  }

  // 2. TOGGLE FAVORITE (LOCAL + REMOTE)
  Future<void> toggleFavorite(Product product) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docRef = _db
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(product.id);

    final exists = _favorites.any((item) => item.id == product.id);

    if (exists) {
      // Remove Locally
      _favorites.removeWhere((item) => item.id == product.id);
      // Remove from Firebase
      await docRef.delete();
    } else {
      // Add Locally
      _favorites.add(product);
      // Add to Firebase
      await docRef.set(product.toFirestore());
    }
    notifyListeners();
  }

  bool isFavorite(Product product) {
    return _favorites.any((item) => item.id == product.id);
  }

  // ADD THIS HERE
  void clearFavorites() {
    _favorites = [];
    notifyListeners();
  }
}