class Product {
  final String id; // Changed from int to String for Firebase compatibility
  final String title;
  final String description;
  final double price;
  final String image;
  bool isFavorite;
  int quantity;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.image,
    this.isFavorite = false,
    this.quantity = 1,
  });

  // Keep this for backward compatibility if you still use Fake Store API
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'].toString(), // Ensure ID is a string
      title: json['title'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
      image: json['image'],
    );
  }

  // --- NEW: FACTORY FOR FIREBASE ---
  factory Product.fromFirestore(Map<String, dynamic> data, String documentId) {
    return Product(
      id: documentId, // Firebase uses the Document ID
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      // Firestore numbers can be int or double, 'as num' handles both safely
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      image: data['image'] ?? '',
      isFavorite: data['isFavorite'] ?? false,
    );
  }

  // --- NEW: CONVERT TO FIREBASE FORMAT ---
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'price': price,
      'image': image,
      'isFavorite': isFavorite,
      // Note: we usually don't store quantity in the product catalog, 
      // only in the User's Cart collection.
    };
  }
}