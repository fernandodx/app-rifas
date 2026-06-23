import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart' show kIsWeb;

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
      if (kIsWeb) {
        GoogleAuthProvider authProvider = GoogleAuthProvider();
        final UserCredential userCredential = await _auth.signInWithPopup(
          authProvider,
        );
        return userCredential.user;
      } else {
        // 1. Trigger the authentication flow.
        final GoogleSignInAccount googleUser = await _googleSignIn
            .authenticate();

        // 2. Obtain the auth details from the request (synchronously).
        final GoogleSignInAuthentication googleAuth = googleUser.authentication;

        // 3. Create a new credential for Firebase using idToken only.
        final AuthCredential credential = GoogleAuthProvider.credential(
          idToken: googleAuth.idToken,
        );

        // 4. Sign in to Firebase with the Google credential.
        final UserCredential userCredential = await _auth.signInWithCredential(
          credential,
        );
        return userCredential.user;
      }
    } on Exception catch (e, s) {
      developer.log('Error during Google sign-in', error: e, stackTrace: s);
      return null;
    }
  }

  // Sign out from all providers.
  Future<void> signOut() async {
    try {
      if (!kIsWeb) {
        await _googleSignIn.signOut();
      }
    } catch (e) {
      developer.log('Error signing out of Google: $e');
    }
    await _auth.signOut();
  }
}
