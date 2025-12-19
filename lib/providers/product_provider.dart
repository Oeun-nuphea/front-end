import 'package:flutter/material.dart';
import '../models/products.dart';
import '../services/product_service.dart';

class ProductProvider with ChangeNotifier {
  final ProductService _productService = ProductService();
  List<Product> _products = [];

  List<Product> get products => _products;

  // Start listening to the Firebase stream
  void loadProducts() {
    _productService.getProducts().listen((productList) {
      _products = productList;
      notifyListeners(); // This tells the UI to rebuild
    });
  }
}