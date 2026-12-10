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

  SearchableJob({
    required this.jobName,
    required this.companyScore,
    required this.companyName,
    required this.location,
    required this.daySincePosted,
    required this.salary,
    required this.index,
    required this.isSaved,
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

  static Future<bool> isJobSaved(
    int index,
    CollectionReference<Map<String, dynamic>>? savedDocData,
  ) async {
    final userId = _auth.currentUser?.uid;
    if (savedDocData == null || userId == null) {
      return false;
    }

    try {
      DocumentSnapshot<Map<String, dynamic>> jobData = await savedDocData
          .doc(index.toString())
          .get();
      return jobData.data()?["isSaved"] ?? false;
    } catch (e) {
      print("Ew. ");
      return false;
    }
  }

  // used to make all collection data for a user's saved jobs local
  static Future<CollectionReference<Map<String, dynamic>>>
  getSavedJobData() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return Future.value(null);
    }

    try {
      CollectionReference<Map<String, dynamic>> result = _firestore
          .collection("users")
          .doc(userId)
          .collection("savedJobs");
      return result;
    } catch (e) {
      return Future.value(null);
    }
  }
}
