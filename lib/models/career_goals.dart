import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_database/firebase_database.dart";

class CareerGoal {
  String title;
  String description;
  bool isCompleted;
  bool isLongTerm;

  CareerGoal({
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.isLongTerm,
  });

  static final _db = FirebaseDatabase.instance.ref();
  static final _auth = FirebaseAuth.instance;
  static Future<List<CareerGoal>> fetchCareerGoals() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    DataSnapshot snapshot;
    try {
      snapshot = await _db.child("users/$userId/careerGoals").get();
    } catch (e) {
      return [];
    }
    final List<CareerGoal> careerGoals = [];

    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      data.forEach((key, value) {
        careerGoals.add(
          CareerGoal(
            title: value["title"],
            description: value["description"],
            isCompleted: value["isCompleted"],
            isLongTerm: value["isLongTerm"],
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
  ) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final newRef = _db.child("users/$userId/careerGoals").push();
    await newRef.set({
      "title": title,
      "courseName": courseName,
      "isCompleted": false,
      "isLongTerm": isLongTerm,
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

    final snapshot = await _db.child("users/$userId/careerGoals").get();
    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      final entry = data.entries.elementAt(index);
      final ref = _db.child("users/$userId/careerGoals/${entry.key}");
      final updatedStatus = !currentCareerGoals[index].isCompleted;
      await ref.update({"isCompleted": updatedStatus});
    }
  }

  static Future<void> renameGoal(
    int index,
    String title,
    List<CareerGoal> currentGoals,
  ) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null || index < 0 || index >= currentGoals.length) return;

    final snapshot = await _db.child("users/$userId/careerGoals").get();
    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      final entry = data.entries.elementAt(index);
      final ref = _db.child("users/$userId/careerGoals/${entry.key}");
      final updatedStatus = title;
      await ref.update({"title": updatedStatus});
    }
  }

  static Future<void> deleteGoal(
    int index,
    List<CareerGoal> currentAssignments,
  ) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null || index < 0 || index >= currentAssignments.length)
      return;

    final snapshot = await _db.child("users/$userId/careerGoals").get();
    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      final entry = data.entries.elementAt(index);
      final ref = _db.child("users/$userId/careerGoals/${entry.key}");
      await ref.remove();
    }
  }
}
