import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Interview {
  const Interview({
    required this.id,
    required this.company,
    required this.role,
    required this.startsAt,
    this.location = '',
    this.notes = '',
  });

  final String id;
  final String company;
  final String role;
  final DateTime startsAt;
  final String location;
  final String notes;

  Map<String, dynamic> toMap() => {
    'company': company,
    'role': role,
    'startsAt': Timestamp.fromDate(startsAt),
    'location': location,
    'notes': notes,
  };

  factory Interview.fromMap(String id, Map<String, dynamic> data) => Interview(
    id: id,
    company: data['company'] as String,
    role: data['role'] as String,
    startsAt: (data['startsAt'] as Timestamp).toDate(),
    location: data['location'] as String? ?? '',
    notes: data['notes'] as String? ?? '',
  );
}

class InterviewRepository {
  CollectionReference<Map<String, dynamic>> get _collection {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Sign in to manage interviews.');
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('interviews');
  }

  Stream<List<Interview>> watch() => _collection.snapshots().map((snapshot) {
    final interviews = snapshot.docs
        .map((doc) => Interview.fromMap(doc.id, doc.data()))
        .toList();
    interviews.sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return interviews;
  });

  Future<void> save(Interview interview) async {
    final ref = interview.id.isEmpty
        ? _collection.doc()
        : _collection.doc(interview.id);
    await ref.set(interview.toMap());
  }

  Future<void> delete(String id) => _collection.doc(id).delete();
}
