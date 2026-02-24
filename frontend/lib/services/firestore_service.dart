import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/incident.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Incident>> incidentsForUser(String uid) {
    return _db
        .collection('incidents')
        .where('ownerId', isEqualTo: uid)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((d) => Incident.fromDocument(d)).toList());
  }

  Future<void> addIncident(Incident incident) async {
    await _db.collection('incidents').add(incident.toMap());
  }

  Future<void> updateIncident(Incident incident) async {
    await _db.collection('incidents').doc(incident.id).update(incident.toMap());
  }

  Future<Incident?> getIncident(String id) async {
    final doc = await _db.collection('incidents').doc(id).get();
    return doc.exists ? Incident.fromDocument(doc) : null;
  }
}
