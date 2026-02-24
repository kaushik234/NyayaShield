import 'package:cloud_firestore/cloud_firestore.dart';

class Incident {
  final String id;
  final String ownerId;
  final String description;
  final Timestamp timestamp;
  final List<String> attachments; // storage paths

  Incident({
    required this.id,
    required this.ownerId,
    required this.description,
    required this.timestamp,
    this.attachments = const [],
  });

  factory Incident.fromDocument(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return Incident(
      id: doc.id,
      ownerId: data['ownerId'],
      description: data['description'],
      timestamp: data['timestamp'],
      attachments: List<String>.from(data['attachments'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'description': description,
      'timestamp': timestamp,
      'attachments': attachments,
    };
  }
}
