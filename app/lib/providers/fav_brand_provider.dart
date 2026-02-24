import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Stream of followed brand names for current user.
final favBrandsProvider = StreamProvider<List<String>>((ref) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return Stream.value([]);
  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('favBrands')
      .orderBy('addedAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((d) => d.id).toList());
});

/// Check if a specific brand is followed.
final isBrandFollowedProvider = StreamProvider.family<bool, String>((ref, brand) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return Stream.value(false);
  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('favBrands')
      .doc(brand)
      .snapshots()
      .map((doc) => doc.exists);
});

/// Toggle follow/unfollow a brand.
Future<void> toggleFavBrand(String brand) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return;
  final ref = FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('favBrands')
      .doc(brand);
  final doc = await ref.get();
  if (doc.exists) {
    await ref.delete();
  } else {
    await ref.set({'addedAt': FieldValue.serverTimestamp()});
  }
}
