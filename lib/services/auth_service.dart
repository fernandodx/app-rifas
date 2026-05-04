import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'dart:developer' as developer;

// AuthService: Handles all authentication-related operations.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  // Stream for auth state changes.
  Stream<User?> get user => _auth.authStateChanges();

  // Sign in with email and password.
  Future<User?> signInWithEmail(String email, String password) async {
    try {
      final UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      developer.log('Error signing in: $e');
      return null;
    }
  }

  // Create a new user with email and password.
  Future<User?> createUserWithEmail(String email, String password) async {
    try {
      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      developer.log('Error creating user: $e');
      return null;
    }
  }

  // Sign in with Google.
  Future<User?> signInWithGoogle() async {
    try {
      // 1. Trigger the authentication flow.
      // The result is non-nullable; it throws on failure/cancellation.
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();

      // 2. Obtain the auth details from the request (synchronously).
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      // 3. Create a new credential for Firebase using idToken only.
      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      // 4. Sign in to Firebase with the Google credential.
      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      return userCredential.user;
    } on Exception catch (e, s) { // Catching a broader exception class to be safe.
      developer.log('Error during Google sign-in', error: e, stackTrace: s);
      // This will catch cancellation errors and other issues.
      return null;
    }
  }

  // Sign out from all providers.
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
