import 'package:cloud_firestore/cloud_firestore.dart';

class Event {
  final String id;
  final String brand;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final String location;
  final bool visitRequired;
  final String? sourceUrl;
  final String? imageUrl;
  final String status; // draft, published, ended
  final DateTime createdAt;
  final int saveCount;

  Event({
    required this.id,
    required this.brand,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.location,
    this.visitRequired = false,
    this.sourceUrl,
    this.imageUrl,
    this.status = 'published',
    required this.createdAt,
    this.saveCount = 0,
  });

  int get dDay => endDate.difference(DateTime.now()).inDays;
  bool get isEnding => dDay <= 2 && dDay >= 0;
  bool get isEnded => DateTime.now().isAfter(endDate);
  int get durationDays => endDate.difference(startDate).inDays;

  factory Event.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Event(
      id: doc.id,
      brand: d['brand'] ?? '',
      title: d['title'] ?? '',
      description: d['description'] ?? '',
      startDate: (d['startDate'] as Timestamp).toDate(),
      endDate: (d['endDate'] as Timestamp).toDate(),
      location: d['location'] ?? '',
      visitRequired: d['visitRequired'] ?? false,
      sourceUrl: d['sourceUrl'],
      imageUrl: d['imageUrl'],
      status: d['status'] ?? 'published',
      createdAt: (d['createdAt'] as Timestamp).toDate(),
      saveCount: (d['saveCount'] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'brand': brand,
    'title': title,
    'description': description,
    'startDate': Timestamp.fromDate(startDate),
    'endDate': Timestamp.fromDate(endDate),
    'location': location,
    'visitRequired': visitRequired,
    'sourceUrl': sourceUrl,
    'imageUrl': imageUrl,
    'status': status,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}
