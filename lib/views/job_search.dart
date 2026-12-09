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
    final jobs = _jobSearchPresenter.getJobs();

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
              children: [],
            ),
    );
  }
}
