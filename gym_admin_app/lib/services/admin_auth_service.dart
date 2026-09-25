import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class AdminAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  static bool _isFirebaseInitialized = false;

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      _isFirebaseInitialized = true;
    } catch (_) {
      _isFirebaseInitialized = false;
    }
  }

  static bool get isConfigured => _isFirebaseInitialized;

  Stream<User?> get authStateChanges {
    if (!_isFirebaseInitialized) {
      return Stream.value(null);
    }
    return _auth.authStateChanges();
  }

  User? get currentUser => _isFirebaseInitialized ? _auth.currentUser : null;

  /// Authenticate and verify admin custom claim
  Future<bool> signInWithEmailPassword(String email, String password) async {
    if (!_isFirebaseInitialized) {
      // Demo fallback: allow admin@gymlearn.com / admin123 for testing
      if (email.trim().toLowerCase() == 'admin@gymlearn.com' && password == 'admin123') {
        return true;
      }
      throw Exception('Firebase not initialized. Use admin@gymlearn.com / admin123 for demo mode.');
    }

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;
      if (user == null) return false;

      // Force refresh token to read latest custom claims
      final idTokenResult = await user.getIdTokenResult(true);
      final isAdmin = idTokenResult.claims?['admin'] == true;

      if (!isAdmin) {
        await _auth.signOut();
        throw Exception('Access denied. Account does not have admin privileges.');
      }

      return true;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Authentication failed');
    }
  }

  Future<void> signOut() async {
    if (_isFirebaseInitialized) {
      await _auth.signOut();
    }
  }
}
