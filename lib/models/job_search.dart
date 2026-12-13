import "package:firebase_auth/firebase_auth.dart";
import 'package:cloud_firestore/cloud_firestore.dart';

class SearchableJob {
  final String jobName;
  // probably gonna go unused but ya never know
  final double companyScore;
  final String companyName;
  final String location;
  // probably also gonna go unused
  final String daySincePosted;
  // because the csv provides an estimated salary range, a String makes most sense, even if it looks dumb interally
  final String salary;
  // the row that the line is on the csv (starts at 0 with the first real entry)
  final int index;
  // when true, ends up on a saved jobs area
  bool isSaved;
  // interview date (doesn't have to exist)
  DateTime? interviewDate;
  // confidence level (1-5, defaults to 3; will have a dictionary that translates these levels to actual string descriptors)
  String? confidenceLevel;

  SearchableJob({
    required this.jobName,
    required this.companyScore,
    required this.companyName,
    required this.location,
    required this.daySincePosted,
    required this.salary,
    required this.index,
    required this.isSaved,
    required this.interviewDate,
    required this.confidenceLevel,
  });

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static Future<void> toggleSaved(int index, bool isSaved) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return;
    }

    // the "index" becomes the ID of the newly added entry (set handles adding and replacing so it's all good)
    _firestore
        .collection("users")
        .doc(userId)
        .collection("savedJobs")
        .doc(index.toString())
        .set({
          "id": index.toString(),
          "isSaved": isSaved,
        }, SetOptions(merge: true));
  }

  static Future<void> editInterviewDate(
    int index,
    DateTime interviewDate,
  ) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return;
    }

    // the "index" becomes the ID of the newly added entry (set handles adding and replacing so it's all good)
    _firestore
        .collection("users")
        .doc(userId)
        .collection("savedJobs")
        .doc(index.toString())
        .set({"interviewDate": interviewDate}, SetOptions(merge: true));
  }

  static Future<void> editConfidenceLevel(
    int index,
    String confidenceLevel,
  ) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return;
    }

    // the "index" becomes the ID of the newly added entry (set handles adding and replacing so it's all good)
    _firestore
        .collection("users")
        .doc(userId)
        .collection("savedJobs")
        .doc(index.toString())
        .set({"confidenceLevel": confidenceLevel}, SetOptions(merge: true));
  }

  static Future<bool> isJobSaved(
    int index,
    Map<String, Map<String, dynamic>>? savedDocData,
  ) async {
    final userId = _auth.currentUser?.uid;
    if (savedDocData == null || userId == null) {
      return false;
    }

    try {
      bool jobData = await savedDocData[index.toString()]?["isSaved"] ?? false;
      return jobData;
    } catch (e) {
      print("Ew. ");
      return false;
    }
  }

  static Future<DateTime?> getInterviewDate(
    int index,
    Map<String, Map<String, dynamic>>? savedDocData,
  ) async {
    final userId = _auth.currentUser?.uid;
    if (savedDocData == null || userId == null) {
      return null;
    }

    try {
      Timestamp? jobData =
          await savedDocData[index.toString()]?["interviewDate"];
      if (jobData != null) {
        return jobData.toDate();
      }
      return null;
    } catch (e) {
      print("No interview date found. Also $e");
      return null;
    }
  }

  static Future<String?> getConfidenceLevel(
    int index,
    Map<String, Map<String, dynamic>>? savedDocData,
  ) async {
    final userId = _auth.currentUser?.uid;
    if (savedDocData == null || userId == null) {
      return null;
    }

    try {
      String? jobData =
          await savedDocData[index.toString()]?["confidenceLevel"];
      return jobData;
    } catch (e) {
      print("No confidence level found.");
      return null;
    }
  }

  // used to make all collection data for a user's saved jobs local
  static Future<Map<String, Map<String, dynamic>>> getSavedJobData() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return Future.value(null);
    }

    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
          .collection("users")
          .doc(userId)
          .collection("savedJobs")
          .get();
      return {for (final doc in snapshot.docs) doc.id: doc.data()};
    } catch (e) {
      return Future.value(null);
    }
  }
}
