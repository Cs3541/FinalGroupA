import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class JobJournalEntry {
  const JobJournalEntry({
    this.id = '',
    required this.company,
    required this.role,
    this.likes = '',
    this.impressions = '',
    this.challenges = '',
    this.improvements = '',
    this.preferences = '',
    this.preferenceRating = 3,
    this.interviewRating,
  });

  final String id,
      company,
      role,
      likes,
      impressions,
      challenges,
      improvements,
      preferences;
  final int preferenceRating;
  final int? interviewRating;

  Map<String, dynamic> toMap() => {
    'company': company,
    'role': role,
    'likes': likes,
    'impressions': impressions,
    'challenges': challenges,
    'improvements': improvements,
    'preferences': preferences,
    'preferenceRating': preferenceRating,
    'interviewRating': interviewRating,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  factory JobJournalEntry.fromMap(String id, Map<String, dynamic> data) =>
      JobJournalEntry(
        id: id,
        company: data['company'] as String? ?? '',
        role: data['role'] as String? ?? '',
        likes: data['likes'] as String? ?? '',
        impressions: data['impressions'] as String? ?? '',
        challenges: data['challenges'] as String? ?? '',
        improvements: data['improvements'] as String? ?? '',
        preferences: data['preferences'] as String? ?? '',
        preferenceRating: (data['preferenceRating'] as num?)?.toInt() ?? 3,
        interviewRating: (data['interviewRating'] as num?)?.toInt(),
      );
}

class JobJournalRepository {
  CollectionReference<Map<String, dynamic>> get _entries {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Sign in to use your journal.');
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('jobJournal');
  }

  Stream<List<JobJournalEntry>> watch() => _entries
      .orderBy('updatedAt', descending: true)
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((doc) => JobJournalEntry.fromMap(doc.id, doc.data()))
            .toList(),
      );

  Future<void> save(JobJournalEntry entry) async {
    final ref = entry.id.isEmpty ? _entries.doc() : _entries.doc(entry.id);
    await ref.set(entry.toMap());
  }

  Future<void> delete(String id) => _entries.doc(id).delete();
}
