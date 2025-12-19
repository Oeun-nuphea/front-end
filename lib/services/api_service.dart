import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/products.dart';

class ApiService {
  // Get an instance of the Firestore database
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<Product>> fetchProducts() async {
    try {
      // 1. Reference the 'products' collection in Firebase
      // .get() retrieves all documents in that collection
      final QuerySnapshot snapshot = await _db.collection('products').get();

      // 2. Map each document into your Product model
      // We pass doc.data() (the fields) and doc.id (the unique document ID)
      return snapshot.docs.map((doc) {
        return Product.fromFirestore(
          doc.data() as Map<String, dynamic>, 
          doc.id,
        );
      }).toList();
      
    } catch (e) {
      // Real-world apps should handle specific errors (e.g., permission denied)
      // debugPrint('Error fetching products from Firebase: $e');
      return [];
    }
  }
}