import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseAuthMethod {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Use the instance getter for GoogleSignIn in v7.x
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  bool _isGoogleSignInInitialized = false;

  // Initialize Google Sign-In
  Future<void> initializeGoogleSignIn({
    String? clientId,
    String? serverClientId,
  }) async {
    if (!_isGoogleSignInInitialized) {
      await _googleSignIn.initialize(
        clientId: clientId,
        serverClientId: serverClientId,
      );
      _isGoogleSignInInitialized = true;
    }
  }

  // Google Sign-In
  Future<User?> signInWithGoogle({
    String? clientId,
    String? serverClientId,
    List<String>? scopes,
  }) async {
    await initializeGoogleSignIn(
      clientId: clientId,
      serverClientId: serverClientId,
    );

    try {
      // 👇 Use authenticate() if you need fine control, but handle cancelation
      final GoogleSignInAccount? account = await _googleSignIn.authenticate(
        scopeHint: scopes ?? <String>['email'],
      );

      // ✅ User canceled sign-in flow
      if (account == null) {
        print('⚠️ Google Sign-In canceled by user');
        return null;
      }

      // ✅ Always await .authentication
      final GoogleSignInAuthentication googleAuth =
          await account.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.idToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );

      return userCredential.user;
    } on GoogleSignInException catch (e) {
      // ✅ Graceful handling of cancelation or other known issues
      if (e.code == GoogleSignInExceptionCode.canceled) {
        print('⚠️ Google Sign-In canceled by the user');
        return null;
      }

      print(
        '❌ GoogleSignIn error: code: ${e.code} ‒ description: ${e.description}',
      );
      return null;
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuth error: ${e.message}');
      return null;
    } catch (e) {
      print('❌ Unexpected error during Google Sign-In: $e');
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await _googleSignIn.signOut();
    } catch (e) {
      print('⚠️ Error during sign-out: $e');
    }
  }

  // Get current user
  User? get currentUser => _auth.currentUser;
}
