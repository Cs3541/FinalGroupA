import 'package:awesomejobs/models/job_search.dart';
import 'package:awesomejobs/presenters/job_search.dart';
import 'package:awesomejobs/widgets/reloadable_screen.dart';
import 'package:flutter/material.dart';

class JobTrackerScreen extends ReloadableScreen {
  JobTrackerScreen({super.key, required super.controller});

  @override
  State<StatefulWidget> createState() => _JobTrackerScreenState();
}

class _JobTrackerScreenState extends ReloadableScreenState<JobTrackerScreen> {
  final JobSearchPresenter _jobSearchPresenter = JobSearchPresenter();
  List<SearchableJob> displayedJobs = [];
  bool _isLoading = true;
  DateTime? newInterviewDate;
  int newConfidenceLevel = 0;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_loadData);
    _loadData();
  }

  Future<void> _loadData() async {
    await _jobSearchPresenter.loadJobs();
    displayedJobs = _jobSearchPresenter
        .getJobs()
        .where((a) => a.isSaved)
        .toList();
    setState(() {
      _isLoading = false;
    }); // Updates the dialog UI
  }

  TextStyle _getStyle(bool isCompleted) {
    if (isCompleted) {
      return TextStyle(decoration: TextDecoration.lineThrough);
    }
    return TextStyle();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Job Tracker"), actions: []),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Expanded(
                    child: Column(
                      children: [const SizedBox(height: 24), buildChildren()],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // returns all searchable jobs that match current filter, or a different text message if filter is empty or nothing matches filter.
  Expanded buildChildren() {
    // empty filter
    if (displayedJobs.isEmpty) {
      return Expanded(
        child: Text(
          "Add jobs in the Job Search screen, and they'll appear here.",
        ),
      );
      // no matching results
    }
    // otherwise, all the matching jobs!
    return Expanded(
      child: ListView.builder(
        itemCount: displayedJobs.length,
        itemBuilder: (context, index) {
          final assignment = displayedJobs[index];
          // formats how interview date displays (and handles if date is null)
          String interviewDateDisplay = "No interview scheduled. ";
          if (displayedJobs[index].interviewDate != null) {
            interviewDateDisplay =
                "Interview on ${displayedJobs[index].interviewDate!.month}/${displayedJobs[index].interviewDate!.day} ";
          }
          return Card(
            //color: Color.fromARGB(255, 230, 255, 231),
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: ListTile(
                // this displays title of the assignment
                // so this is probably where text formatting code goes???
                title: Text.rich(
                  TextSpan(
                    children: <TextSpan>[
                      TextSpan(
                        text: "${displayedJobs[index].companyName}\n",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(
                        text: "${displayedJobs[index].jobName}\n",
                        style: TextStyle(),
                      ),
                      TextSpan(
                        text: interviewDateDisplay,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: "Fully confident", style: TextStyle()),
                    ],
                  ),
                ),
                trailing: SizedBox(
                  width: 320,
                  child: Row(
                    spacing: 32,
                    children: [
                      Expanded(child: Text(displayedJobs[index].location)),
                      Expanded(child: Text(displayedJobs[index].salary)),
                      Expanded(
                        child: IconButton(
                          onPressed: () async {
                            await _editJob(assignment.index);
                            setState(() {});
                          },
                          icon: Icon(Icons.edit),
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
    );
  }

  Future<void> _editJob(int index) async {
    newInterviewDate = _jobSearchPresenter.jobs
        .firstWhere((test) => test.index == index)
        .interviewDate;
    newConfidenceLevel = _jobSearchPresenter.jobs
        .firstWhere((test) => test.index == index)
        .confidenceLevel;
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Edit Job"),
              content: Text(""),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _pickDate,
                      icon: Icon(Icons.calendar_month),
                      label: const Text('Open Calendar'),
                    ),
                    /*Checkbox(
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
                    const Text("Long Term"),*/
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ) /*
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
                    */,
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  // used to select an interview date for a given job
  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: newInterviewDate ?? DateTime.now(),
      firstDate: DateTime(2026),
      lastDate: DateTime(2126),
    );

    if (picked != null && picked != newInterviewDate) {
      setState(() {
        newInterviewDate = picked;
      });
    }
  }
}
