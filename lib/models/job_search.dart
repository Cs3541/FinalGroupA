import 'package:cloud_firestore/cloud_firestore.dart';
import 'practice.dart';
import 'package:firebase_auth/firebase_auth.dart';

enum JobDataset { software, ai }

class SearchableJob {
  SearchableJob({
    required this.jobName,
    required this.companyName,
    required this.location,
    required this.salary,
    required this.index,
    this.dataset = JobDataset.software,
    this.experience = '',
    this.education = '',
    this.year = '',
    this.primarySkill = '',
    this.aiRisk = '',
    this.isSaved = false,
    this.interviewDate,
    this.interviewCompany,
    this.confidenceLevel,
  });

  final String jobName, companyName, location, salary;
  final int index;
  final JobDataset dataset;
  final String experience, education, year, primarySkill, aiRisk;
  bool isSaved;
  DateTime? interviewDate;
  String? confidenceLevel;
  PracticeSettings? practice;
  String? interviewCompany;

  // Preserve legacy software IDs; AI rows have their own namespace.
  String get id => dataset == JobDataset.software ? '$index' : 'ai_$index';
  String get interviewId => 'job_$id';
  bool get isAi => dataset == JobDataset.ai;
  String get heading => isAi ? jobName : companyName;
  String get details => isAi
      ? 'Experience: $experience\nEducation: $education\nDataset year: $year${primarySkill.isEmpty ? '' : '\nPrimary skill: $primarySkill'}${aiRisk.isEmpty ? '' : '\nAI risk: $aiRisk'}'
      : jobName;
}

class SavedJobRepository {
  DocumentReference<Map<String, dynamic>> get _user {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Sign in to save jobs.');
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  Stream<Map<String, Map<String, dynamic>>> watch() => _user
      .collection('savedJobs')
      .snapshots()
      .map((snapshot) => {for (final doc in snapshot.docs) doc.id: doc.data()});

  Future<void> save(
    SearchableJob job, {
    DateTime? appointment,
    String? company,
    String? confidence,
    PracticeSettings? practice,
  }) async {
    if (appointment != null && !appointment.isAfter(DateTime.now())) {
      throw ArgumentError('Choose a future interview time.');
    }
    final user = _user;
    final batch = FirebaseFirestore.instance.batch();
    batch.set(user.collection('savedJobs').doc(job.id), {
      'id': job.id,
      'dataset': job.dataset.name,
      'isSaved': true,
      if (appointment != null) 'interviewDate': Timestamp.fromDate(appointment),
      if (appointment != null)
        'interviewCompany': company?.trim() ?? job.companyName,
      'confidenceLevel': ?confidence,
      if (appointment != null) 'practice': practice?.toMap(),
    }, SetOptions(merge: true));
    if (appointment != null) {
      batch.set(user.collection('interviews').doc(job.interviewId), {
        'jobId': job.id,
        'practice': practice?.toMap(),
        'company': company?.trim() ?? job.companyName,
        'role': job.jobName,
        'location': job.location,
        'startsAt': Timestamp.fromDate(appointment),
      }, SetOptions(merge: true));
    }
    await batch.commit();
  }

  // Removing a saved job also removes its linked appointment.
  Future<void> remove(SearchableJob job) async {
    final user = _user;
    final batch = FirebaseFirestore.instance.batch();
    batch.delete(user.collection('savedJobs').doc(job.id));
    batch.delete(user.collection('interviews').doc(job.interviewId));
    await batch.commit();
  }
}

// Each dataset keeps its own filter selection when switching search modes.
class JobFilters {
  JobFilters({
    this.location,
    this.experience,
    this.education,
    this.year,
    this.primarySkill,
    this.aiRisk,
    this.savedOnly = false,
  });
  String? location, experience, education, year, primarySkill, aiRisk;
  bool savedOnly;
  int get count =>
      [
        location,
        experience,
        education,
        year,
        primarySkill,
        aiRisk,
      ].whereType<String>().length +
      (savedOnly ? 1 : 0);
  bool matches(SearchableJob job) =>
      (location == null || job.location == location) &&
      (experience == null || job.experience == experience) &&
      (education == null || job.education == education) &&
      (year == null || job.year == year) &&
      (primarySkill == null || job.primarySkill == primarySkill) &&
      (aiRisk == null || job.aiRisk == aiRisk) &&
      (!savedOnly || job.isSaved);
  JobFilters copy() => JobFilters(
    location: location,
    experience: experience,
    education: education,
    year: year,
    primarySkill: primarySkill,
    aiRisk: aiRisk,
    savedOnly: savedOnly,
  );
}
