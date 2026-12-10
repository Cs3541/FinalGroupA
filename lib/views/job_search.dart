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
  List<SearchableJob> displayedJobs = [];
  bool _isLoading = true;
  String searchFilter = "";

  final TextEditingController _searchController = TextEditingController();

  Future<void> _searchJobs() async {
    searchFilter = _searchController.text;
    displayedJobs = _jobSearchPresenter
        .getJobs()
        .where(
          (a) => a.jobName.toLowerCase().contains(
            searchFilter.trim().toLowerCase(),
          ),
        )
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _jobSearchPresenter.loadJobs();
    displayedJobs = _jobSearchPresenter.getJobs();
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
      appBar: AppBar(
        title: const Text("Search Software Engineering Jobs"),
        actions: [],
      ),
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
                      children: [
                        TextField(
                          controller: _searchController,
                          decoration: const InputDecoration(
                            labelText: 'Job Title',
                            hintText: 'Example: Software Engineer',
                            border: OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(height: 12),

                        ElevatedButton(
                          onPressed: () {
                            _searchJobs();
                            setState(() {});
                          },
                          child: const Text('Search'),
                        ),

                        const SizedBox(height: 24),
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
                                    title: Text.rich(
                                      TextSpan(
                                        children: <TextSpan>[
                                          TextSpan(
                                            text:
                                                "${displayedJobs[index].companyName} ",
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          TextSpan(
                                            text: displayedJobs[index].jobName,
                                            style: TextStyle(),
                                          ),
                                        ],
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
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
