import 'package:flutter/material.dart';
import '../models/products.dart';

class FavoriteProvider with ChangeNotifier {
  List<Product> _favorites = [];

  List<Product> get favorites => _favorites;

  void toggleFavorite(Product product) {
    product.isFavorite = !product.isFavorite;

    if (product.isFavorite) {
      _favorites.add(product);
    } else {
      _favorites.removeWhere((item) => item.id == product.id);
    }
    notifyListeners();
  }

  bool isFavorite(Product product) {
    return _favorites.any((item) => item.id == product.id);
  }
}
