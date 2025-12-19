import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  // 1. Create a reference to the Firebase Auth instance
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // 2. Real Signup (Saves user to the Cloud)
  Future<bool> signUp(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password,
      );
      return true; // Success
    } on FirebaseAuthException catch (e) {
      // Common errors: 'email-already-in-use', 'weak-password'
      print("Signup Error: ${e.code}");
      return false;
    } catch (e) {
      return false;
    }
  }

  // 3. Real Login (Checks credentials against the Cloud)
  Future<bool> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password,
      );
      return true; // Success
    } on FirebaseAuthException catch (e) {
      // Common errors: 'user-not-found', 'wrong-password'
      print("Login Error: ${e.code}");
      return false;
    } catch (e) {
      return false;
    }
  }

  // 4. Logout
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // 5. Get the current user (Helper)
  User? get currentUser => _auth.currentUser;
}

//Important Reminder
// Before you run this code, make sure you have done this in the Firebase Web Console:

// Go to Authentication > Sign-in method.

// Click Email/Password and click Enable.

// Hit Save.

// Next Step
// Now that your AuthService is ready, we need to update your LoginScreen UI to use these functions.