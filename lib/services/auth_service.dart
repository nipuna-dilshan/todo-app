import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService({FirebaseAuth? auth}) : _firebaseAuth = auth;

  final FirebaseAuth? _firebaseAuth;

  FirebaseAuth get _auth => _firebaseAuth ?? FirebaseAuth.instance;

  Stream<bool> authStateChanges() {
    return _auth.authStateChanges().map((user) => user != null);
  }

  String? get displayName => _auth.currentUser?.displayName;

  String? get email => _auth.currentUser?.email;

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    return _withFriendlyErrors(() async {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthServiceException(
          'We could not finish creating your account. Please try again.',
        );
      }
      await user.updateDisplayName(name.trim());
    });
  }

  Future<void> signIn({required String email, required String password}) {
    return _withFriendlyErrors(() async {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    });
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _withFriendlyErrors(() {
      return _auth.sendPasswordResetEmail(email: email.trim());
    });
  }

  Future<void> signOut() {
    return _withFriendlyErrors(_auth.signOut);
  }

  Future<T> _withFriendlyErrors<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on FirebaseAuthException catch (error) {
      throw AuthServiceException(_friendlyMessage(error.code));
    }
  }

  String _friendlyMessage(String code) {
    return switch (code) {
      'invalid-email' => 'Enter a valid email address.',
      'email-already-in-use' => 'An account already exists for that email.',
      'weak-password' =>
        'Choose a stronger password with at least 6 characters.',
      'user-not-found' => 'No account was found for that email address.',
      'wrong-password' ||
      'invalid-credential' => 'The email address or password is incorrect.',
      'user-disabled' => 'This account is disabled. Please contact support.',
      'too-many-requests' => 'Too many attempts. Please try again later.',
      'network-request-failed' =>
        'Check your internet connection and try again.',
      'operation-not-allowed' => 'Email and password sign-in is disabled. Enable it in Firebase Console.',
      'requires-recent-login' => 'Please sign in again and retry.',
      _ => 'Something went wrong. Please try again.',
    };
  }
}

class AuthServiceException implements Exception {
  const AuthServiceException(this.message);

  final String message;
}
