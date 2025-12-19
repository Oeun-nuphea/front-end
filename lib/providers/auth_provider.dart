import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // 1. Added this import
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _loggedIn = false;
  String? _email;
  String? _name;

  bool get loggedIn => _loggedIn;
  String? get email => _email;
  String? get name => _name;

  // Login with email & password
  Future<bool> login(String email, String password) async {
    final success = await _authService.login(email, password);
    if (success) {
      _loggedIn = true;
      _email = email;
      // Use the name from Firebase if available, otherwise use email split
      _name = FirebaseAuth.instance.currentUser?.displayName ?? email.split('@')[0];
      notifyListeners();
    }
    return success;
  }

  // Sign up
  Future<bool> signUp(String email, String password) async {
    return await _authService.signUp(email, password);
  }

  // Logout - UPDATED TO BE ASYNCHRONOUS
  Future<void> logout() async {
    // 2. This is the most important line for multi-user safety
    await FirebaseAuth.instance.signOut(); 
    
    _loggedIn = false;
    _email = null;
    _name = null; 
    notifyListeners();
  }

  // Update name
  Future<void> updateName(String newName) async {
    // 3. Optional: Sync the name change to Firebase as well
    await FirebaseAuth.instance.currentUser?.updateDisplayName(newName);
    _name = newName;
    notifyListeners();
  }
}