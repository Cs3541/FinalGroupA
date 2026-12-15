import 'package:cloud_firestore/cloud_firestore.dart';
import 'practice.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Interview {
  const Interview({
    required this.id,
    required this.company,
    required this.role,
    required this.startsAt,
    this.location = '',
    this.notes = '',
    this.jobId,
    this.practice,
  });

  final String id;
  final String company;
  final String role;
  final DateTime startsAt;
  final String location;
  final String notes;
  final String? jobId;
  final PracticeSettings? practice;

  Map<String, dynamic> toMap() => {
    'company': company,
    'role': role,
    'startsAt': Timestamp.fromDate(startsAt),
    'location': location,
    'notes': notes,
    'practice': practice?.toMap(),
    if (jobId != null) 'jobId': jobId,
  };

  factory Interview.fromMap(String id, Map<String, dynamic> data) => Interview(
    id: id,
    company: data['company'] as String,
    role: data['role'] as String,
    startsAt: (data['startsAt'] as Timestamp).toDate(),
    location: data['location'] as String? ?? '',
    notes: data['notes'] as String? ?? '',
    practice: PracticeSettings.read(data['practice']),
    jobId: data['jobId'] as String?,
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
    if (interview.jobId != null &&
        !interview.startsAt.isAfter(DateTime.now())) {
      throw ArgumentError('Choose a future interview time.');
    }
    final batch = FirebaseFirestore.instance.batch();
    batch.set(ref, interview.toMap());
    if (interview.jobId != null) {
      batch.set(
        _collection.parent!.collection('savedJobs').doc(interview.jobId),
        {
          'interviewDate': Timestamp.fromDate(interview.startsAt),
          'interviewCompany': interview.company,
          'practice': interview.practice?.toMap(),
        },
        SetOptions(merge: true),
      );
    }
    await batch.commit();
  }

  Future<void> delete(String id) async {
    final ref = _collection.doc(id);
    final snapshot = await ref.get();
    final jobId = snapshot.data()?['jobId'] as String?;
    final batch = FirebaseFirestore.instance.batch();
    batch.delete(ref);
    if (jobId != null) {
      batch.set(_collection.parent!.collection('savedJobs').doc(jobId), {
        'interviewDate': FieldValue.delete(),
        'practice': FieldValue.delete(),
      }, SetOptions(merge: true));
    }
    await batch.commit();
  }
}
