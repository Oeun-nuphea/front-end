import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _loggedIn = false;
  String? _email;
  String? _name; // <-- new field

  bool get loggedIn => _loggedIn;
  String? get email => _email;
  String? get name => _name; // <-- getter for ProfileScreen

  // Login with email & password
  Future<bool> login(String email, String password) async {
    final success = await _authService.login(email, password);
    if (success) {
      _loggedIn = true;
      _email = email;
      _name ??= email.split('@')[0]; // default name = first part of email
      notifyListeners();
    }
    return success;
  }

  // Sign up
  Future<bool> signUp(String email, String password) async {
    return await _authService.signUp(email, password);
  }

  // Logout
  void logout() {
    _loggedIn = false;
    _email = null;
    _name = null; // clear name
    notifyListeners();
  }

  // Update name (used in ProfileScreen)
  void updateName(String newName) {
    _name = newName;
    notifyListeners();
  }
}
