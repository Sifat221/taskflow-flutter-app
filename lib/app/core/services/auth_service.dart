import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {

  final FirebaseAuth _auth = FirebaseAuth.instance;

  static bool _googleInitialized = false;

  User? get currentUser => _auth.currentUser;

  String? get currentUserId => _auth.currentUser?.uid;

  String? get currentUserEmail => _auth.currentUser?.email;

  bool get isAuthenticated => _auth.currentUser != null;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  static Future<void> initializeGoogleSignIn() async {

    if (_googleInitialized) return;

    await GoogleSignIn.instance.initialize();

    _googleInitialized = true;
  }


  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {

    try {

      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

    } on FirebaseAuthException catch (e) {

      throw Exception(_getAuthError(e));
    }
  }

  Future<UserCredential> signUpWithEmailAndPassword({
    required String email,
    required String password,
  }) async {

    try {

      return await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

    } on FirebaseAuthException catch (e) {

      throw Exception(_getAuthError(e));
    }
  }

  Future<UserCredential> signInWithGoogle() async {

    try {

      final googleUser =
      await GoogleSignIn.instance.authenticate();

      final authorization = await googleUser.authorizationClient
          .authorizationForScopes(
        const ['email', 'profile'],
      );

      final credential = GoogleAuthProvider.credential(
        accessToken: authorization?.accessToken,
        idToken: googleUser.authentication.idToken,
      );

      return await _auth.signInWithCredential(credential);

    } on FirebaseAuthException catch (e) {

      throw Exception(_getAuthError(e));

    } catch (e) {

      debugPrint('Google Sign In Error: $e');

      rethrow;
    }
  }


  Future<void> signOut() async {

    try {

      await GoogleSignIn.instance.signOut();

    } catch (e) {

      debugPrint('Google Sign Out Error: $e');
    }

    await _auth.signOut();
  }


  String _getAuthError(FirebaseAuthException error) {

    switch (error.code) {

      case 'user-not-found':
        return 'No account found with this email.';

      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect.';

      case 'email-already-in-use':
        return 'This email is already registered.';

      case 'weak-password':
        return 'Password should be at least 6 characters.';

      case 'invalid-email':
        return 'Please enter a valid email address.';

      case 'network-request-failed':
        return 'Network error. Check your internet connection.';

      default:
        return error.message ?? 'Authentication failed.';
    }
  }
}
