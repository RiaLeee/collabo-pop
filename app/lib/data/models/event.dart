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
  final String? endCondition; // null or 'soldout'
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
    this.endCondition,
    required this.createdAt,
    this.saveCount = 0,
  });

  /// 종료일 기준 남은 일수 (내부 계산용).
  int get dDayEnd => endDate.difference(DateTime.now()).inDays;

  /// 표시용 D-day: 진행 예정은 시작일 기준, 나머지는 종료일 기준.
  int get dDay => isUpcoming
      ? startDate.difference(DateTime.now()).inDays
      : dDayEnd;

  bool get isEnding => endCondition != 'soldout' && dDayEnd <= 2 && dDayEnd >= 0;
  bool get isEnded => endCondition != 'soldout' && DateTime.now().isAfter(endDate);
  bool get isUpcoming => DateTime.now().isBefore(startDate);
  bool get isSoldoutType => endCondition == 'soldout';
  int get durationDays => endDate.difference(startDate).inDays;

  factory Event.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Event(
      id: doc.id,
      brand: d['brand'] ?? '',
      title: d['title'] ?? '',
      description: d['description'] ?? '',
      startDate: (d['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (d['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      location: d['location'] ?? '',
      visitRequired: d['visitRequired'] ?? false,
      sourceUrl: d['sourceUrl'],
      imageUrl: d['imageUrl'],
      status: d['status'] ?? 'published',
      endCondition: d['endCondition'],
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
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
    if (endCondition != null) 'endCondition': endCondition,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}
