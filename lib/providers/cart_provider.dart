import 'package:flutter/material.dart';
import '../models/products.dart';

class CartProvider extends ChangeNotifier {
  final List<Product> _cartItems = [];

  List<Product> get cartItems => _cartItems;

  // Add product to cart (increase quantity if already exists)
  void addToCart(Product product) {
    final index = _cartItems.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      _cartItems[index].quantity += 1;
    } else {
      product.quantity = 1;
      _cartItems.add(product);
    }
    notifyListeners();
  }

  // Remove product completely from cart
  void removeFromCart(Product product) {
    _cartItems.removeWhere((p) => p.id == product.id);
    notifyListeners();
  }

  // Increase quantity for a product
  void increaseQuantity(Product product) {
    final index = _cartItems.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      _cartItems[index].quantity += 1;
      notifyListeners();
    }
  }

  // Decrease quantity for a product (remove if quantity becomes 0)
  // Decrease quantity for a product (STOP at 1)
  void decreaseQuantity(Product product) {
    final index = _cartItems.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      // Only decrease if it's greater than 1
      if (_cartItems[index].quantity > 1) {
        _cartItems[index].quantity -= 1;
        notifyListeners();
      }
      // Do nothing if quantity is 1 (user must use trash icon)
    }
  }

  // Total items count (optional)
  int get totalItems => _cartItems.fold(0, (sum, item) => sum + item.quantity);

  // Total price considering quantity
  double get totalPrice =>
      _cartItems.fold(0, (sum, item) => sum + item.price * item.quantity);

  // Clear cart completely
  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }
}
