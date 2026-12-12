import 'package:awesomejobs/models/job_search.dart';
import 'package:awesomejobs/presenters/job_search.dart';
import 'package:flutter/material.dart';

// used to refresh this screen whenever it is selected from main navigation
// this ensures it's up to date with any new saved jobs
// a similar function will probably have to be added to job search
class JobTrackerNotifier extends ChangeNotifier {
  void reloadData() => notifyListeners();
}

class JobTrackerScreen extends StatefulWidget {
  final JobTrackerNotifier controller;
  const JobTrackerScreen({super.key, required this.controller});

  @override
  State<StatefulWidget> createState() => _JobTrackerScreenState();
}

class _JobTrackerScreenState extends State<JobTrackerScreen> {
  final JobSearchPresenter _jobSearchPresenter = JobSearchPresenter();
  List<SearchableJob> displayedJobs = [];
  bool _isLoading = true;
  String searchFilter = "";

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
                        text: displayedJobs[index].jobName,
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
                        child: Checkbox(
                          value: assignment.isSaved,
                          onChanged: (_) async {
                            await _jobSearchPresenter.toggleSaved(
                              assignment.index,
                              !assignment.isSaved,
                            );
                            setState(() {});
                          },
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

  // might need to remove this if android emulator doesn't work
  @override
  void dispose() {
    widget.controller.removeListener(_loadData);
    super.dispose();
  }
}
