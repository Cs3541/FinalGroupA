import 'package:uuid/uuid.dart';

import '../models/career_goals.dart';

class CareerGoalsPresenter {
  final List<CareerGoal> _careerGoals = [];

  final uuid = Uuid();

  List<CareerGoal> get careerGoals => _careerGoals;

  Future<void> loadCareerGoals() async {
    final fetched = await CareerGoal.fetchCareerGoals();
    _careerGoals
      ..clear()
      ..addAll(fetched);
  }

  Future<void> addCareerGoal(
    String title,
    String description,
    bool isLongTerm,
  ) async {
    String id = await CareerGoal.addCareerGoal(title, description, isLongTerm);
    _careerGoals.add(
      CareerGoal(
        title: title,
        description: description,
        isCompleted: false,
        isLongTerm: isLongTerm,
        id: id,
      ),
    );
  }

  Future<void> toggleCompleted(String id) async {
    await CareerGoal.updateCompletionStatus(id, _careerGoals);
    CareerGoal goal = careerGoals.firstWhere((test) => test.id == id);
    goal.isCompleted = !goal.isCompleted;
  }

  int get totalCareerGoals => _careerGoals.length;

  int get completedCareerGoals =>
      _careerGoals.where((a) => a.isCompleted).length;

  double get completionRatio =>
      totalCareerGoals == 0 ? 0 : completedCareerGoals / totalCareerGoals;

  // feel like this is probably neccessary
  CareerGoal getCareerGoal(int index) {
    return _careerGoals[index];
  }

  Future<void> renameCareerGoal(String id, String title) async {
    await CareerGoal.renameGoal(id, _careerGoals, title);
    careerGoals.firstWhere((test) => test.id == id).title = title;
  }

  Future<void> setLongTermCareerGoal(String id, bool isLongTerm) async {
    await CareerGoal.setLongTermCareerGoal(id, _careerGoals, isLongTerm);
    careerGoals.firstWhere((test) => test.id == id).isLongTerm = isLongTerm;
  }

  int getNumberOfCareerGoals() {
    return _careerGoals.length;
  }

  Future<void> removeAt(String id) async {
    await CareerGoal.deleteGoal(id, _careerGoals);
    _careerGoals.removeAt(careerGoals.indexWhere((test) => test.id == id));
  }
}
