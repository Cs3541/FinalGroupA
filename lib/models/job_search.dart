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

    final newRef = _firestore
        .collection("users")
        .doc(userId)
        .collection("savedJobs")
        .doc(index.toString());
    // database update
    newRef.update({"isSaved": isSaved});
  }
}
