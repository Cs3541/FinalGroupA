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
    final List<CareerGoal> careerGoals = [];

    if (snapshot != null) {
      final data = Map<String, dynamic>.from(snapshot as Map);
      data.forEach((key, value) {
        careerGoals.add(
          CareerGoal(
            title: value["title"],
            description: value["description"],
            isCompleted: value["isCompleted"],
            isLongTerm: value["isLongTerm"],
            id: value["id"],
          ),
        );
      });
    }
    return careerGoals;
  }

  static Future<void> addCareerGoal(
    String title,
    String courseName,
    bool isLongTerm,
    String id,
  ) async {
    final userId = _auth.currentUser?.uid;

    if (userId == null) return;

    final newRef = _firestore
        .collection("users")
        .doc(userId)
        .collection("careerGoals");
    await newRef.add({
      "title": title,
      "courseName": courseName,
      "isCompleted": false,
      "isLongTerm": isLongTerm,
      "id": id,
    });
  }

  static Future<void> updateCompletionStatus(
    int index,
    List<CareerGoal> currentCareerGoals,
  ) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null || index < 0 || index >= currentCareerGoals.length) {
      return;
    }
    // uses id matching because index matching is bad and for losers
    String id = currentCareerGoals[index].id;

    final newRef = _firestore
        .collection("users")
        .doc(userId)
        .collection("careerGoals")
        .doc(id);
    final updatedStatus = !currentCareerGoals[index].isCompleted;

    // offline update
    currentCareerGoals[index].isCompleted = updatedStatus;
    // database update
    newRef.update({"isCompleted": updatedStatus});
  }

  static Future<void> renameGoal(
    int index,
    List<CareerGoal> currentCareerGoals,
    String newTitle,
  ) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null || index < 0 || index >= currentCareerGoals.length) {
      return;
    }
    // uses id matching because index matching is bad and for losers
    String id = currentCareerGoals[index].id;

    final newRef = _firestore
        .collection("users")
        .doc(userId)
        .collection("careerGoals")
        .doc(id);
    // offline update
    currentCareerGoals[index].title = newTitle;
    // database update
    newRef.update({"title": newTitle});
  }

  static Future<void> deleteGoal(
    int index,
    List<CareerGoal> currentCareerGoals,
  ) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null || index < 0 || index >= currentCareerGoals.length) {
      return;
    }
    // uses id matching because index matching is bad and for losers
    String id = currentCareerGoals[index].id;

    final newRef = _firestore
        .collection("users")
        .doc(userId)
        .collection("careerGoals")
        .doc(id);
    // offline update
    currentCareerGoals.removeAt(index);
    // database update
    newRef.delete();
  }
}
