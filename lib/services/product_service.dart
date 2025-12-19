import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/products.dart';

class ProductService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Get a stream of products (updates in real-time)
  Stream<List<Product>> getProducts() {
    return _db.collection('products').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Product.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }
}