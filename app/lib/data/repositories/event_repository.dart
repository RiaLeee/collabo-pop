import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event.dart';

class EventRepository {
  final _col = FirebaseFirestore.instance.collection('events');

  Stream<List<Event>> watchPublished() => _col
      .where('status', isEqualTo: 'published')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Event.fromFirestore).toList());

  Stream<List<Event>> watchEnding() => _col
      .where('status', isEqualTo: 'published')
      .where('endDate', isGreaterThan: Timestamp.now())
      .orderBy('endDate')
      .limit(10)
      .snapshots()
      .map((s) => s.docs.map(Event.fromFirestore).toList()
        ..removeWhere((e) => e.dDay > 2));

  Future<Event?> getById(String id) async {
    final doc = await _col.doc(id).get();
    return doc.exists ? Event.fromFirestore(doc) : null;
  }

  Future<List<Event>> search(String query) async {
    final q = query.toLowerCase();
    final snap = await _col
        .where('status', isEqualTo: 'published')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .get();
    return snap.docs
        .map(Event.fromFirestore)
        .where((e) =>
            e.title.toLowerCase().contains(q) ||
            e.brand.toLowerCase().contains(q))
        .toList();
  }
}
