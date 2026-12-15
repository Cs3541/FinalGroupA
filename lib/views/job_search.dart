import 'package:awesomejobs/models/job_search.dart';
import 'package:awesomejobs/presenters/job_search.dart';
import 'package:awesomejobs/widgets/reloadable_screen.dart';
import 'package:flutter/material.dart';
import '/views/profile_screen.dart';

class JobSearchScreen extends ReloadableScreen {
  JobSearchScreen({super.key, required super.controller});

  @override
  State<StatefulWidget> createState() => _JobSearchScreenState();
}

class _JobSearchScreenState extends ReloadableScreenState<JobSearchScreen> {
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
    widget.controller.addListener(_loadData);
    _loadData();
  }

  Future<void> _loadData() async {
    await _jobSearchPresenter.loadJobs();
    displayedJobs = _jobSearchPresenter.getJobs();
    _searchJobs();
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
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        title: const Text("Search Software Engineering Jobs"),
        actions: [IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProfileScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.account_circle), color: Theme.of(context).colorScheme.onPrimary,
              )],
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

                        ElevatedButton.icon(
                          onPressed: () {
                            _searchJobs();
                            setState(() {});
                          },
                          icon: const Icon(Icons.search),
                          label: const Text('Search'),
                        ),

                        const SizedBox(height: 24),
                        buildChildren(),
                      ],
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
    if (searchFilter == "") {
      return Expanded(
        child: Text("Type a job name, then press Search to see results."),
      );
      // no matching results
    } else if (displayedJobs.isEmpty) {
      return Expanded(
        child: Text("No jobs match your filter. Try shortening your search."),
      );
    }
    // otherwise, all the matching jobs!
    return Expanded(
      child: ListView.builder(
        itemCount: displayedJobs.length,
        itemBuilder: (context, index) {
          final assignment = displayedJobs[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Company and job information
                  Text.rich(
                    TextSpan(
                      children: <TextSpan>[
                        TextSpan(
                          text: "${assignment.companyName}\n",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(text: assignment.jobName),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Location, salary, and save checkbox
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          assignment.location,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 12),

                      Expanded(
                        child: Text(
                          assignment.salary,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      Checkbox(
                        value: assignment.isSaved,
                        onChanged: (_) async {
                          await _jobSearchPresenter.toggleSaved(
                            assignment.index,
                            !assignment.isSaved,
                          );
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
