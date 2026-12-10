import 'package:awesomejobs/models/job_search.dart';
import 'package:awesomejobs/presenters/job_search.dart';
import 'package:flutter/material.dart';

class JobSearchScreen extends StatefulWidget {
  const JobSearchScreen({super.key});

  @override
  State<StatefulWidget> createState() => _JobSearchScreenState();
}

class _JobSearchScreenState extends State<JobSearchScreen> {
  final JobSearchPresenter _jobSearchPresenter = JobSearchPresenter();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _jobSearchPresenter.loadJobs();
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
    List<SearchableJob> displayedJobs = _jobSearchPresenter.getJobs();
    return Scaffold(
      appBar: AppBar(
        title: const Text("Software Engineering Jobs"),
        actions: [],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              mainAxisAlignment: MainAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text("Search Jobs"),
                      Expanded(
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
                                  title: Text(
                                    displayedJobs[index].jobName,
                                    style: _getStyle(
                                      displayedJobs[index].isSaved,
                                    ),
                                  ),
                                  trailing: SizedBox(
                                    width: 196,
                                    child: Row(
                                      spacing: 64,
                                      children: [
                                        Expanded(
                                          child: Checkbox(
                                            value: assignment.isSaved,
                                            onChanged: (_) async {
                                              await _jobSearchPresenter
                                                  .toggleSaved(
                                                    assignment.index,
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
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
