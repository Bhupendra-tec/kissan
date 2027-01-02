import 'package:cloud_firestore/cloud_firestore.dart';

class AgriAdvisoryModel {
  final String id;
  final String title;
  final String dateLabel;
  final String content;
  final DateTime? createdAt;

  const AgriAdvisoryModel({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.content,
    this.createdAt,
  });

  factory AgriAdvisoryModel.fromMap(Map<String, dynamic> map, String docId) {
    return AgriAdvisoryModel(
      id: docId,
      title: map['title'] ?? 'AGRI ADVISORY TIP',
      dateLabel: map['dateLabel'] ?? map['date'] ?? 'Today',
      content: map['content'] ?? map['message'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'dateLabel': dateLabel,
      'content': content,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
