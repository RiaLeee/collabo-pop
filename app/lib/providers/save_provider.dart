import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/event.dart';
import 'auth_provider.dart';

final isSavedProvider = StreamProvider.family<bool, String>((ref, eventId) {
  ref.watch(authProvider);
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return Stream.value(false);
  return FirebaseFirestore.instance
      .collection('users').doc(uid)
      .collection('saved').doc(eventId)
      .snapshots()
      .map((doc) => doc.exists);
});

final isNotifyProvider = StreamProvider.family<bool, String>((ref, eventId) {
  ref.watch(authProvider);
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return Stream.value(false);
  return FirebaseFirestore.instance
      .collection('users').doc(uid)
      .collection('notifications').doc(eventId)
      .snapshots()
      .map((doc) => doc.exists);
});

final savedEventsProvider = StreamProvider<List<Event>>((ref) {
  ref.watch(authProvider);
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return Stream.value([]);
  return FirebaseFirestore.instance
      .collection('users').doc(uid)
      .collection('saved')
      .orderBy('savedAt', descending: true)
      .snapshots()
      .asyncMap((snapshot) async {
    final eventIds = snapshot.docs.map((d) => d.id).toList();
    if (eventIds.isEmpty) return [];
    final eventDocs = await FirebaseFirestore.instance
        .collection('events')
        .where(FieldPath.documentId, whereIn: eventIds)
        .get();
    return eventDocs.docs.map(Event.fromFirestore).toList();
  });
});

/// 회원 최대 저장 수.
const kMemberSaveLimit = 5;

/// 저장 토글 결과.
enum SaveResult { ok, loginRequired, limitReached, failed }

/// 마지막 에러 메시지 (디버깅용).
String? lastSaveError;

/// 저장 토글.
/// - 비회원: 저장 불가 (loginRequired)
/// - 회원: [kMemberSaveLimit]개까지
/// - 프리미엄: 무제한
Future<SaveResult> toggleSave(String eventId) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null || user.isAnonymous) return SaveResult.loginRequired;

  try {
    final savedRef = FirebaseFirestore.instance
        .collection('users').doc(user.uid)
        .collection('saved').doc(eventId);
    final eventRef = FirebaseFirestore.instance
        .collection('events').doc(eventId);
    final doc = await savedRef.get();

    if (doc.exists) {
      // 해제는 항상 가능
      await savedRef.delete();
      await eventRef.set(
        {'saveCount': FieldValue.increment(-1)},
        SetOptions(merge: true),
      );
    } else {
      // 프리미엄 여부 확인
      final userDoc = await FirebaseFirestore.instance
          .collection('users').doc(user.uid).get();
      final isPremium = (userDoc.data()?['isPremium'] as bool?) ?? false;

      if (!isPremium) {
        final count = await FirebaseFirestore.instance
            .collection('users').doc(user.uid)
            .collection('saved').count().get();
        if ((count.count ?? 0) >= kMemberSaveLimit) return SaveResult.limitReached;
      }

      await savedRef.set({'savedAt': FieldValue.serverTimestamp()});
      await eventRef.set(
        {'saveCount': FieldValue.increment(1)},
        SetOptions(merge: true),
      );
    }
    return SaveResult.ok;
  } catch (e, st) {
    lastSaveError = e.toString();
    debugPrint('[toggleSave] error: $e\n$st');
    return SaveResult.failed;
  }
}

/// D-1 알림 토글. 저장된 이벤트의 endDate를 함께 기록.
Future<bool> toggleNotify(String eventId, DateTime endDate) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return false;
  try {
    final ref = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('notifications').doc(eventId);
    final doc = await ref.get();
    if (doc.exists) {
      await ref.delete();
    } else {
      await ref.set({
        'endDate': Timestamp.fromDate(endDate),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    return true;
  } catch (e, st) {
    debugPrint('[toggleNotify] error: $e\n$st');
    return false;
  }
}
