import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/event.dart';

final isBookmarkedProvider = StreamProvider.family<bool, String>((ref, eventId) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return Stream.value(false);
  return FirebaseFirestore.instance
      .collection('users').doc(uid)
      .collection('saved').doc(eventId)
      .snapshots()
      .map((doc) => doc.exists);
});

final savedEventsProvider = StreamProvider<List<Event>>((ref) {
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

Future<void> toggleBookmark(String eventId) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return;
  final savedRef = FirebaseFirestore.instance
      .collection('users').doc(uid)
      .collection('saved').doc(eventId);
  final eventRef = FirebaseFirestore.instance
      .collection('events').doc(eventId);
  final doc = await savedRef.get();
  if (doc.exists) {
    await savedRef.delete();
    await eventRef.update({'saveCount': FieldValue.increment(-1)});
  } else {
    await savedRef.set({'savedAt': FieldValue.serverTimestamp()});
    await eventRef.update({'saveCount': FieldValue.increment(1)});
  }
}
