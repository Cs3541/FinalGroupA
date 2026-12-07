import 'package:flutter/material.dart';

import 'package:awesomejobs/models/career_goals.dart';

import '../widgets/add_fab.dart';

import 'package:awesomejobs/presenters/career_goals.dart';

class CareerGoalsScreen extends StatefulWidget {
  const CareerGoalsScreen({super.key});

  @override
  State<StatefulWidget> createState() => _CareerGoalsScreenState();
}

class _CareerGoalsScreenState extends State<CareerGoalsScreen> {
  final CareerGoalsPresenter _careerGoalsPresenter = CareerGoalsPresenter();
  bool _isLoading = true;
  String? selectedCompletionFilter;
  final List<String> _completedGoalStates = ["Completed", "Incomplete"];
  final List<String> _longTermGoalStates = ["Short-Term", "Long-Term"];
  String _newCareerGoalTitle = "";
  bool _newCareerGoalLongTerm = false;
  //List<String> _goalNames = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      await _careerGoalsPresenter.loadCareerGoals();
    } catch (e) {
      debugPrint('Failed to load career goals: $e');
    }
    setState(() {
      _isLoading = false;
    });
  }

  void _showAddCareerGoalDialog() {
    bool _newCareerGoalLongTerm = false;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Goal"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                decoration: const InputDecoration(hintText: "Enter title"),
                onChanged: (value) {
                  _newCareerGoalTitle = value;
                },
              ),
              const SizedBox(height: 12),
              Checkbox(
                value: _newCareerGoalLongTerm,
                onChanged: (value) => setState(() {
                  _newCareerGoalLongTerm = value ?? false;
                }),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                if (_newCareerGoalTitle.trim().isNotEmpty) {
                  await _careerGoalsPresenter.addCareerGoal(
                    _newCareerGoalTitle.trim(),
                    "Description currently uneditable but that's okay",
                    _newCareerGoalLongTerm,
                  );
                  setState(() {});
                  Navigator.pop(context);
                }
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _renameCareerGoal(int index) async {
    String newAssignmentTitle = "";

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Rename Career Goal"),
          content: TextField(
            autofocus: true,
            decoration: const InputDecoration(hintText: "Enter title"),
            onChanged: (value) {
              newAssignmentTitle = value;
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                if (newAssignmentTitle.trim().isNotEmpty) {
                  setState(() {
                    _careerGoalsPresenter.renameCareerGoal(
                      index,
                      newAssignmentTitle.trim(),
                    );
                  });
                }
                Navigator.pop(context);
              },
              child: const Text("Rename"),
            ),
          ],
        );
      },
    );
  }

  TextStyle _getStyle(bool isCompleted) {
    if (isCompleted) {
      return TextStyle(decoration: TextDecoration.lineThrough);
    }
    return TextStyle();
  }

  @override
  Widget build(BuildContext context) {
    final careerGoals = _careerGoalsPresenter.careerGoals;
    final List<CareerGoal> displayedCareerGoals;
    // if no course filter, move into completion filter
    if (selectedCompletionFilter == null) {
      displayedCareerGoals = careerGoals;
    } else if (selectedCompletionFilter == "Completed") {
      displayedCareerGoals = careerGoals.where((a) => a.isCompleted).toList();
    } else {
      displayedCareerGoals = careerGoals.where((a) => !a.isCompleted).toList();
    }
    // otherwise start with course filter and filter from there
    /*
     = _selectedCourseFilter == null
        ? assignments
        : assignments
              .where((a) => a.courseName == _selectedCourseFilter)
              .toList();
              */

    return Scaffold(
      appBar: AppBar(
        title: const Text("Career Goals"),
        actions: [
          /*if (_courseNames.isNotEmpty)
            DropdownButton<String>(
              hint: const Text(
                "Filter by course",
                style: TextStyle(color: Colors.white),
              ),
              dropdownColor: Colors.blue[100],
              value: _selectedCourseFilter,
              onChanged: (value) {
                setState(() {
                  _selectedCourseFilter = value;
                });
              },
              /*items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text("All Courses"),
                ),
                ..._courseNames.map(
                  (name) => DropdownMenuItem(value: name, child: Text(name)),
                ),
              ],
              */
            ),
            */
          DropdownButton<String>(
            hint: const Text(
              "Filter by completion",
              style: TextStyle(color: Colors.white),
            ),
            dropdownColor: Colors.green[100],
            value: selectedCompletionFilter,
            onChanged: (value) {
              setState(() {
                selectedCompletionFilter = value;
              });
            },
            items: [
              const DropdownMenuItem<String>(
                value: null,
                child: Text("Completed & Incomplete"),
              ),
              ..._completedGoalStates.map(
                (name) => DropdownMenuItem(value: name, child: Text(name)),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: displayedCareerGoals.length,
              itemBuilder: (context, index) {
                final assignment = displayedCareerGoals[index];
                return Card(
                  //color: Color.fromARGB(255, 230, 255, 231),
                  child: Padding(
                    padding: const EdgeInsets.all(14.0),
                    child: ListTile(
                      // this displays title of the assignment
                      // so this is probably where text formatting code goes???
                      title: Text(
                        _careerGoalsPresenter.getCareerGoal(index).title,
                        style: _getStyle(
                          _careerGoalsPresenter
                              .getCareerGoal(index)
                              .isCompleted,
                        ),
                      ),
                      trailing: SizedBox(
                        width: 196,
                        child: Row(
                          spacing: 64,
                          children: [
                            Expanded(
                              child: Checkbox(
                                value: assignment.isCompleted,
                                onChanged: (_) async {
                                  await _careerGoalsPresenter.toggleCompleted(
                                    index,
                                  );
                                  setState(() {});
                                },
                              ),
                            ),
                            Expanded(
                              child: IconButton(
                                onPressed: () async {
                                  await _renameCareerGoal(index);
                                  setState(() {});
                                },
                                icon: Icon(Icons.edit),
                              ),
                            ),
                            Expanded(
                              child: IconButton(
                                onPressed: () async {
                                  await _careerGoalsPresenter.removeAt(index);
                                  setState(() {});
                                },
                                icon: Icon(Icons.delete),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: AddFab(onPressed: _showAddCareerGoalDialog),
    );
  }
}
