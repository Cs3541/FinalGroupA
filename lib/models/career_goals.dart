import "package:firebase_auth/firebase_auth.dart";
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';

class CareerGoal {
  String title;
  String description;
  bool isCompleted;
  bool isLongTerm;
  String id;

  CareerGoal({
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.isLongTerm,
    required this.id,
  });

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;
  static Future<List<CareerGoal>> fetchCareerGoals() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    QuerySnapshot snapshot;
    try {
      snapshot = await _firestore
          .collection("users")
          .doc(userId)
          .collection("careerGoals")
          .get();
    } catch (e) {
      return [];
    }
    final List<CareerGoal> careerGoals = snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return CareerGoal(
        title: data["title"],
        description: data["description"],
        isCompleted: data["isCompleted"],
        isLongTerm: data["isLongTerm"],
        id: data["id"],
      );
    }).toList();

    return careerGoals;
  }

  // returns the id of the created CareerGoal so that it can be mirrored by the one used locally
  static Future<String> addCareerGoal(
    String title,
    String description,
    bool isLongTerm,
  ) async {
    final userId = _auth.currentUser?.uid;

    if (userId == null) return "noID";

    final newRef = await _firestore
        .collection("users")
        .doc(userId)
        .collection("careerGoals")
        .add({
          "title": title,
          "description": description,
          "isCompleted": false,
          "isLongTerm": isLongTerm,
        });
    String docId = newRef.id;
    newRef.update({"id": docId});
    return docId;
  }

  static Future<void> updateCompletionStatus(
    String id,
    List<CareerGoal> currentCareerGoals,
  ) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return;
    }
    // uses id matching because index matching is bad and for losers
    final newRef = _firestore
        .collection("users")
        .doc(userId)
        .collection("careerGoals")
        .doc(id);
    // this is some beautiful id searching through the array which should be used everywhere else
    final updatedStatus = !currentCareerGoals
        .firstWhere((test) => test.id == id)
        .isCompleted;

    // database update
    newRef.update({"isCompleted": updatedStatus});
  }

  static Future<void> renameGoal(
    String id,
    List<CareerGoal> currentCareerGoals,
    String newTitle,
  ) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return;
    }

    final newRef = _firestore
        .collection("users")
        .doc(userId)
        .collection("careerGoals")
        .doc(id);
    // database update
    newRef.update({"title": newTitle});
  }

  static Future<void> setLongTermCareerGoal(
    String id,
    List<CareerGoal> currentCareerGoals,
    bool isLongTerm,
  ) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return;
    }

    final newRef = _firestore
        .collection("users")
        .doc(userId)
        .collection("careerGoals")
        .doc(id);
    // database update
    newRef.update({"isLongTerm": isLongTerm});
  }

  static Future<void> deleteGoal(
    String id,
    List<CareerGoal> currentCareerGoals,
  ) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return;
    }

    final newRef = _firestore
        .collection("users")
        .doc(userId)
        .collection("careerGoals")
        .doc(id);
    // database update
    newRef.delete();
  }
}
