import 'package:flutter/material.dart';

import 'package:awesomejobs/models/career_goals.dart';

import '../widgets/add_fab.dart';
import '/views/profile_screen.dart';
import 'package:awesomejobs/presenters/career_goals.dart';

class CareerGoalsScreen extends StatefulWidget {
  const CareerGoalsScreen({super.key});

  @override
  State<StatefulWidget> createState() => _CareerGoalsScreenState();
}

class _CareerGoalsScreenState extends State<CareerGoalsScreen> {
  final CareerGoalsPresenter _careerGoalsPresenter = CareerGoalsPresenter();
  bool _isLoading = true;
  String _newCareerGoalTitle = "";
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
    }); // Updates the dialog UI
  }

  void _showAddCareerGoalDialog() {
    bool _newCareerGoalLongTerm = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Checkbox(
                        value: _newCareerGoalLongTerm,
                        onChanged: (value) {
                          setDialogState(() {
                            _newCareerGoalLongTerm = value ?? false;
                          });
                        },
                      ),
                      const Text("Long Term"),
                    ],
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
      },
    );
  }

  Future<void> _renameCareerGoal(String id) async {
    String newAssignmentTitle = _careerGoalsPresenter.careerGoals
        .firstWhere((test) => test.id == id)
        .title;
    bool newCareerGoalLongTerm = _careerGoalsPresenter.careerGoals
        .firstWhere((test) => test.id == id)
        .isLongTerm;
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Edit Career Goal"),
              content: TextFormField(
                initialValue: _careerGoalsPresenter.careerGoals
                    .firstWhere((test) => test.id == id)
                    .title,
                autofocus: true,
                decoration: const InputDecoration(hintText: "Enter title"),
                onChanged: (value) {
                  newAssignmentTitle = value;
                },
              ),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Checkbox(
                      value: newCareerGoalLongTerm,
                      onChanged: (value) {
                        setDialogState(() {
                          newCareerGoalLongTerm =
                              value ??
                              _careerGoalsPresenter.careerGoals
                                  .firstWhere((test) => test.id == id)
                                  .isLongTerm;
                        });
                      },
                    ),
                    const Text("Long Term"),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () async {
                        if (newAssignmentTitle.trim().isNotEmpty) {
                          setState(() {
                            _careerGoalsPresenter.renameCareerGoal(
                              id,
                              newAssignmentTitle.trim(),
                            );
                            _careerGoalsPresenter.setLongTermCareerGoal(
                              id,
                              newCareerGoalLongTerm,
                            );
                          });
                        }
                        Navigator.pop(context);
                      },
                      child: const Text("Save"),
                    ),
                  ],
                ),
              ],
            );
          },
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
    final colorScheme = Theme.of(context).colorScheme;
    final careerGoals = _careerGoalsPresenter.careerGoals;
    // short and long term are separated by different lists to make them easier to display
    final List<CareerGoal> displayedCareerGoalsShortTerm = careerGoals
        .where((a) => !a.isLongTerm)
        .toList();
    final List<CareerGoal> displayedCareerGoalsLongTerm = careerGoals
        .where((a) => a.isLongTerm)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Career Goals"), 
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      actions: [
        IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProfileScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.account_circle), color: Theme.of(context).colorScheme.onPrimary,
              )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              mainAxisAlignment: MainAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                setUpCareerGoalDisplay(
                  displayedCareerGoalsShortTerm,
                  "Short-Term Goals",
                ),
                setUpCareerGoalDisplay(
                  displayedCareerGoalsLongTerm,
                  "Long-Term Goals",
                ),
              ],
            ),

      floatingActionButton: AddFab(onPressed: _showAddCareerGoalDialog),
    );
  }

  // Displays career goals based on given goals. Used twice just above this piece of code.
  Expanded setUpCareerGoalDisplay(
    List<CareerGoal> displayedCareerGoals,
    String sectionTitle,
  ) {
    return Expanded(
      child: Column(
        children: [
          Text(sectionTitle),
          Expanded(
            child: ListView.builder(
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
                        displayedCareerGoals[index].title,
                        style: _getStyle(
                          displayedCareerGoals[index].isCompleted,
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
                                    assignment.id,
                                  );
                                  setState(() {});
                                },
                              ),
                            ),
                            Expanded(
                              child: IconButton(
                                onPressed: () async {
                                  await _renameCareerGoal(assignment.id);
                                  setState(() {});
                                },
                                icon: Icon(Icons.edit),
                              ),
                            ),
                            Expanded(
                              child: IconButton(
                                onPressed: () async {
                                  await _careerGoalsPresenter.removeAt(
                                    assignment.id,
                                  );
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
          ),
        ],
      ),
    );
  }
}
