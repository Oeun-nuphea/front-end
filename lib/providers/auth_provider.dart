import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _loggedIn = false;
  String? _email;
  String? _name;

  bool get loggedIn => _loggedIn;
  String? get email => _email;
  String? get name => _name;

  // 1. Constructor: Checks if a user is already signed in when the app starts
  AuthProvider() {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      _loggedIn = true;
      _email = currentUser.email;
      _name = currentUser.displayName ?? _email?.split('@')[0];
    }
  }

  // Email/Password login
  Future<bool> login(String email, String password) async {
    try {
      final success = await _authService.login(email, password);
      if (success) {
        final user = FirebaseAuth.instance.currentUser;
        _loggedIn = true;
        _email = user?.email;
        _name = user?.displayName ?? _email?.split('@')[0];
        notifyListeners();
      }
      return success;
    } catch (e) {
      debugPrint("Login Error: $e");
      return false;
    }
  }

  // Email/Password sign up
  Future<bool> signUp(String email, String password) async {
    try {
      return await _authService.signUp(email, password);
    } catch (e) {
      debugPrint("SignUp Error: $e");
      return false;
    }
  }

  // Google login
  Future<bool> loginWithGoogle() async {
    try {
      final userCredential = await _authService.signInWithGoogle();
      if (userCredential != null) {
        _loggedIn = true;
        _email = userCredential.user?.email;
        _name = userCredential.user?.displayName ?? _email?.split('@')[0];
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Google Login Error: $e");
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _authService.signOut();
    _loggedIn = false;
    _email = null;
    _name = null;
    notifyListeners();
  }

  // Update display name
  Future<void> updateName(String newName) async {
    try {
      await FirebaseAuth.instance.currentUser?.updateDisplayName(newName);
      // Reload user to get updated data from Firebase
      await FirebaseAuth.instance.currentUser?.reload();
      _name = newName;
      notifyListeners();
    } catch (e) {
      debugPrint("Update Name Error: $e");
    }
  }
}