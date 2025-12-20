import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // 1. Create a private instance of GoogleSignIn
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Email/Password Signup
  Future<bool> signUp(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return true;
    } catch (e) {
      print("Signup Error: $e");
      return false;
    }
  }

  // Email/Password Login
  Future<bool> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return true;
    } catch (e) {
      print("Login Error: $e");
      return false;
    }
  }

  // Google Sign-In
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // 2. Trigger the standard sign-in flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) return null; // User canceled the picker

      // 3. Obtain the auth details
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // 4. Create the credential for Firebase
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 5. Sign in to Firebase with the Google credential
      return await _auth.signInWithCredential(credential);
    } catch (e) {
      print('Google Sign-In error: $e');
      return null;
    }
  }

  // Logout
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      // 6. Also sign out from Google to allow user to switch accounts next time
      await _googleSignIn.signOut();
    } catch (e) {
      print('Sign out error: $e');
    }
  }

  // Current user
  User? get currentUser => _auth.currentUser;
}