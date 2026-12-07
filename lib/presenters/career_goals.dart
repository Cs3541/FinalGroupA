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
    String id = uuid.v4();
    await CareerGoal.addCareerGoal(title, description, isLongTerm, id);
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

  Future<void> toggleCompleted(int index) async {
    await CareerGoal.updateCompletionStatus(index, _careerGoals);
    _careerGoals[index].isCompleted = !_careerGoals[index].isCompleted;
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

  Future<void> renameCareerGoal(int index, String title) async {
    await CareerGoal.renameGoal(index, _careerGoals, title);
    _careerGoals[index].title = title;
  }

  int getNumberOfCareerGoals() {
    return _careerGoals.length;
  }

  Future<void> removeAt(int index) async {
    await CareerGoal.deleteGoal(index, _careerGoals);
    _careerGoals.removeAt(index);
  }
}
