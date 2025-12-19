class OrderItem {
  final String id;
  final String productId;
  final String userId; // The magic key
  final String title;
  final double price;

  OrderItem({
    required this.id,
    required this.productId,
    required this.userId,
    required this.title,
    required this.price,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'userId': userId,
      'title': title,
      'price': price,
      'orderedAt': DateTime.now(),
    };
  }
}