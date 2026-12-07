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

  static Future<void> addCareerGoal(
    String title,
    String description,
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
      "description": description,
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
    // database update
    newRef.delete();
  }
}
