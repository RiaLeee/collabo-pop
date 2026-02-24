import 'package:cloud_firestore/cloud_firestore.dart';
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

  Future<UserCredential> signUpWithEmail(String email, String password) async {
    UserCredential cred;
    if (_auth.currentUser?.isAnonymous == true) {
      final credential = EmailAuthProvider.credential(email: email, password: password);
      cred = await _auth.currentUser!.linkWithCredential(credential);
    } else {
      cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    }
    await cred.user?.sendEmailVerification();
    // Firestore 유저 문서 생성
    if (cred.user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(cred.user!.uid)
          .set({
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
        'isPremium': false,
      }, SetOptions(merge: true));
    }
    return cred;
  }

  Future<UserCredential> signInWithEmail(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    // 기존 유저도 Firestore 문서 보장
    if (cred.user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(cred.user!.uid)
          .set({
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
        'isPremium': false,
      }, SetOptions(merge: true));
    }
    return cred;
  }

  Future<void> resendVerification() async {
    await _auth.currentUser?.sendEmailVerification();
  }

  Future<bool> checkEmailVerified() async {
    await _auth.currentUser?.reload();
    final user = _auth.currentUser;
    if (user != null && user.emailVerified) {
      // 인증 완료 시 Firestore 유저 문서 보장
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'email': user.email ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'isPremium': false,
      }, SetOptions(merge: true));
      return true;
    }
    return false;
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() => _auth.signOut();
}
