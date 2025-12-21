class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final String image;
  bool isFavorite;
  int quantity;
  final bool isPopular; // <-- ADD THIS LINE

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.image,
    this.isFavorite = false,
    this.quantity = 1,
    this.isPopular = false, // <-- ADD THIS LINE
  });

  factory Product.fromFirestore(Map<String, dynamic> data, String documentId) {
    return Product(
      id: documentId,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      image: data['image'] ?? '',
      isFavorite: data['isFavorite'] ?? false,
      isPopular: data['isPopular'] ?? false, // <-- ADD THIS LINE
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'price': price,
      'image': image,
      'isFavorite': isFavorite,
      'isPopular': isPopular, // <-- ADD THIS LINE
    };
  }
}