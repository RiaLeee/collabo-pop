import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

final authServiceProvider = Provider((_) => AuthService());

class AuthService {
  final _auth = FirebaseAuth.instance;

  Future<void> signInAnonymously() async {
    if (_auth.currentUser == null) {
      await _auth.signInAnonymously();
    }
  }

  Future<UserCredential> signInWithGoogle() async {
    final provider = GoogleAuthProvider();
    if (_auth.currentUser?.isAnonymous == true) {
      return await _auth.currentUser!.linkWithProvider(provider);
    }
    return await _auth.signInWithProvider(provider);
  }

  Future<void> signOut() => _auth.signOut();
}
