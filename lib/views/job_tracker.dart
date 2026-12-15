import 'package:flutter/material.dart';

import '../presenters/job_search.dart';
import '../widgets/reloadable_screen.dart';
import '../widgets/job_card.dart';
import 'job_appointment_dialog.dart';
import 'profile_screen.dart';

class JobTrackerScreen extends ReloadableScreen {
  JobTrackerScreen({super.key, required super.controller, this.presenter});
  final JobSearchPresenter? presenter;
  @override
  State<JobTrackerScreen> createState() => _JobTrackerScreenState();
}

class _JobTrackerScreenState extends State<JobTrackerScreen> {
  late final JobSearchPresenter _presenter;
  @override
  void initState() {
    super.initState();
    _presenter = widget.presenter ?? JobSearchPresenter();
    widget.controller.addListener(_reload);
    _reload();
  }

  void _reload() {
    _presenter.loadJobs();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_reload);
    if (widget.presenter == null) _presenter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _presenter,
      builder: (context, _) {
        final jobs = _presenter.jobs.where((job) => job.isSaved).toList();
        return Scaffold(
          appBar: AppBar(
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            title: const Text('Job Tracker'),
            actions: [
              IconButton(
                icon: const Icon(Icons.account_circle),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProfileScreen()),
                ),
              ),
            ],
          ),
          body: _presenter.loading
              ? const Center(child: CircularProgressIndicator())
              : _presenter.error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_presenter.error!),
                      TextButton(
                        onPressed: _reload,
                        child: const Text('Retry'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          assignment.salary,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          await _editJob(index, assignment.index);
                          setState(() {});
                        },
                        icon: const Icon(Icons.edit),
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: jobs.isEmpty
                      ? const Text(
                          "Add jobs in the Job Search screen, and they'll appear here.",
                        )
                      : ListView.builder(
                          itemCount: jobs.length,
                          itemBuilder: (context, index) => JobCard(
                            job: jobs[index],
                            tracking: true,
                            actions: [
                              IconButton(
                                tooltip: 'Edit saved job',
                                icon: const Icon(Icons.edit),
                                onPressed: () => showJobAppointment(
                                  context,
                                  _presenter,
                                  jobs[index],
                                  tracking: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
        );
      },
    );
  }
}
