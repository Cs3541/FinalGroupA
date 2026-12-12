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
  final List<String> confidenceLevelNames = [
    "Utterly unprepared", // 0 (confidence level 1)
    "Barely ready",
    "Decently confident",
    "Pretty ready",
    "Absolutely prepared", // 4 (confidence level 5)
  ];
  String? newConfidenceLevel;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_loadData);
    _loadData();
  }

  Future<void> _loadData() async {
    await _jobSearchPresenter.loadJobs();
    displayedJobs.clear();
    displayedJobs = _jobSearchPresenter
        .getJobs()
        .where((a) => a.isSaved)
        .toList();
    setState(() {
      _isLoading = false;
    }); // Updates the dialog UI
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
          String interviewDateDisplay = "No interview scheduled ";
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
                      TextSpan(
                        text: _jobConfidenceLevelFormatter(
                          displayedJobs[index].confidenceLevel,
                        ),
                        style: TextStyle(),
                      ),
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
                            await _editJob(index, assignment.index);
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

  Future<void> _editJob(int displayedJobIndex, int assignmentIndex) async {
    newInterviewDate = _jobSearchPresenter.jobs
        .firstWhere((test) => test.index == assignmentIndex)
        .interviewDate;
    newConfidenceLevel = _jobSearchPresenter.jobs
        .firstWhere((test) => test.index == assignmentIndex)
        .confidenceLevel;
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Edit Job"),
              content: Text.rich(
                TextSpan(
                  children: <TextSpan>[
                    TextSpan(
                      text: "${displayedJobs[displayedJobIndex].companyName}\n",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text: "${displayedJobs[displayedJobIndex].jobName}\n",
                      style: TextStyle(),
                    ),
                  ],
                ),
              ),
              actions: [
                Padding(
                  padding: EdgeInsetsGeometry.all(8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () async {
                          if (await _pickDate()) {
                            setDialogState(() {});
                          }
                        },
                        icon: Icon(Icons.calendar_month),
                        label: Text(_jobInterviewDateFormatter()),
                      ),
                      DropdownMenu<String>(
                        initialSelection: newConfidenceLevel.toString(),
                        label: const Text('Select Quantity'),
                        onSelected: (String? value) {
                          if (value != null) {
                            setState(() => newConfidenceLevel = value);
                          }
                        },
                        dropdownMenuEntries: confidenceLevelNames.map((
                          String levelName,
                        ) {
                          return DropdownMenuEntry<String>(
                            value: levelName,
                            label: levelName.toString(),
                          );
                        }).toList(),
                      ),
                      /*ElevatedButton.icon(
                        onPressed: () async {
                          if (await _pickConfidenceLevel()) {
                            setDialogState(() {});
                          }
                        },
                        icon: Icon(Icons.connect_without_contact_outlined),
                        label: Text(
                          _jobConfidenceLevelFormatter(newConfidenceLevel),
                        ),
                      ),*/
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () async {
                          setState(() {
                            if (newInterviewDate != null) {
                              _jobSearchPresenter.editInterviewDate(
                                assignmentIndex,
                                newInterviewDate!,
                              );
                            }
                            if (newConfidenceLevel != 0) {
                              _jobSearchPresenter.editConfidenceLevel(
                                assignmentIndex,
                                newConfidenceLevel,
                              );
                            }
                          });
                          Navigator.pop(context);
                        },
                        child: const Text("Save"),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // used to select an interview date for a given job
  // returns true if the dialogState needs to be updated (which is whenever a new date is selected)
  Future<bool> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: newInterviewDate ?? DateTime.now(),
      firstDate: DateTime(2026),
      lastDate: DateTime(2126),
    );

    if (picked != null && picked != newInterviewDate) {
      newInterviewDate = picked;
      return true;
    }
    return false;
  }

  // used to select a confidence level for a given job
  // returns true if the dialogState needs to be updated (which is whenever a new date is selected)
  Future<bool> _pickConfidenceLevel() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: newInterviewDate ?? DateTime.now(),
      firstDate: DateTime(2026),
      lastDate: DateTime(2126),
    );

    if (picked != null && picked != newInterviewDate) {
      newInterviewDate = picked;
      return true;
    }
    return false;
  }

  // used so that the stateful widget that contains the editJob interview date button updates properly
  // now based off of newInterviewDate so it updates immediately when the calendar is changed!
  String _jobInterviewDateFormatter() {
    String interviewDateDisplay = "No interview scheduled";
    if (newInterviewDate != null) {
      interviewDateDisplay =
          "Interview on ${newInterviewDate!.month}/${newInterviewDate!.day}";
    }
    return interviewDateDisplay;
  }

  // used for the statefulwidget but the confidence level display
  String _jobConfidenceLevelFormatter(int displayConfidenceLevel) {
    final List<String> confidenceLevelNames = [
      "Utterly unprepared", // 0 (confidence level 1)
      "Barely ready",
      "Decently confident",
      "Pretty ready",
      "Absolutely prepared", // 4 (confidence level 5)
    ];
    String result =
        confidenceLevelNames[(displayConfidenceLevel - 1).clamp(0, 4)];
    return result;
  }
}
