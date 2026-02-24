import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'premium_provider.dart';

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

/// 관심 브랜드 토글 결과.
enum BrandResult { ok, loginRequired, limitReached, failed }

/// Toggle follow/unfollow a brand.
/// - 비회원: 불가 (loginRequired)
/// - 회원: [kMemberBrandLimit]개까지
/// - 프리미엄: 무제한
Future<BrandResult> toggleFavBrand(String brand) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null || user.isAnonymous) return BrandResult.loginRequired;

  try {
    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favBrands')
        .doc(brand);
    final doc = await ref.get();

    if (doc.exists) {
      await ref.delete();
    } else {
      final userDoc = await FirebaseFirestore.instance
          .collection('users').doc(user.uid).get();
      final isPremium = (userDoc.data()?['isPremium'] as bool?) ?? false;

      if (!isPremium) {
        final count = await FirebaseFirestore.instance
            .collection('users').doc(user.uid)
            .collection('favBrands').count().get();
        if ((count.count ?? 0) >= kMemberBrandLimit) return BrandResult.limitReached;
      }

      await ref.set({'addedAt': FieldValue.serverTimestamp()});
    }
    return BrandResult.ok;
  } catch (e, st) {
    debugPrint('[toggleFavBrand] error: $e\n$st');
    return BrandResult.failed;
  }
}
