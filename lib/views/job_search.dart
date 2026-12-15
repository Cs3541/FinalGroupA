import 'package:flutter/material.dart';

import '../models/job_search.dart';
import '../presenters/job_search.dart';
import '../widgets/reloadable_screen.dart';
import '../widgets/job_card.dart';
import 'job_appointment_dialog.dart';
import 'profile_screen.dart';
import 'job_filters_sheet.dart';
import 'job_journal_screen.dart';

class JobSearchScreen extends ReloadableScreen {
  JobSearchScreen({super.key, required super.controller, this.presenter});
  final JobSearchPresenter? presenter;
  @override
  State<JobSearchScreen> createState() => _JobSearchScreenState();
}

class _JobSearchScreenState extends State<JobSearchScreen> {
  late final JobSearchPresenter _presenter;
  final _search = TextEditingController();
  final _drafts = {for (final dataset in JobDataset.values) dataset: ''};
  final _queries = {for (final dataset in JobDataset.values) dataset: ''};
  final _filters = {
    for (final dataset in JobDataset.values) dataset: JobFilters(),
  };
  JobDataset _dataset = JobDataset.software;
  final Set<String> _busy = {};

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
    _search.dispose();
    if (widget.presenter == null) _presenter.dispose();
    super.dispose();
  }

  void _runSearch() => setState(() => _queries[_dataset] = _search.text.trim());

  Future<void> _showFilters() async {
    final dataset = _dataset;
    final filters = await showJobFilters(
      context,
      dataset: dataset,
      jobs: _presenter.jobs,
      filters: _filters[dataset]!,
    );
    if (filters != null && mounted) {
      setState(() {
        _filters[dataset] = filters;
        _queries[dataset] = _search.text.trim();
      });
    }
  }

  Future<void> _remove(SearchableJob job) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove saved job?'),
        content: const Text('This also removes its linked calendar interview.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy.add(job.id));
    try {
      await _presenter.remove(job);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not remove job. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy.remove(job.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _presenter,
      builder: (context, _) {
        final query = _queries[_dataset]!;
        final results = _presenter.search(
          _dataset,
          query,
          filters: _filters[_dataset],
        );
        return Scaffold(
          appBar: AppBar(
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            title: Text(
              _dataset == JobDataset.software
                  ? 'Search Software Engineering Jobs'
                  : 'Search AI Careers',
            ),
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
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: SegmentedButton<JobDataset>(
                          segments: const [
                            ButtonSegment(
                              value: JobDataset.software,
                              label: Text('Software Jobs'),
                            ),
                            ButtonSegment(
                              value: JobDataset.ai,
                              label: Text('AI Careers'),
                            ),
                          ],
                          selected: {_dataset},
                          onSelectionChanged: (selection) => setState(() {
                            _drafts[_dataset] = _search.text;
                            _dataset = selection.single;
                            _search.text = _drafts[_dataset]!;
                          }),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(builder: (_) => const JobJournalScreen()),
                        ),
                        icon: const Icon(Icons.book_outlined),
                        label: const Text('Job Search Journal'),
                      ),
                      if (_dataset == JobDataset.ai)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: Text(
                            'Explore career data by country and year, including future projections. These are not current job postings.',
                          ),
                        ),
                      TextField(
                        controller: _search,
                        onSubmitted: (_) => _runSearch(),
                        decoration: const InputDecoration(
                          labelText: 'Job Title',
                          hintText: 'Example: Software Engineer',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _runSearch,
                        icon: const Icon(Icons.search),
                        label: const Text('Search'),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed:
                                _presenter.loading || _presenter.error != null
                                ? null
                                : _showFilters,
                            icon: const Icon(Icons.filter_list),
                            label: Text(
                              'Filters (${_filters[_dataset]!.count})',
                            ),
                          ),
                          if (!_presenter.loading && _presenter.error == null)
                            Text(
                              '${results.length} ${results.length == 1 ? 'result' : 'results'}',
                            ),
                          if (_filters[_dataset]!.count > 0)
                            TextButton(
                              onPressed: () => setState(
                                () => _filters[_dataset] = JobFilters(),
                              ),
                              child: const Text('Clear filters'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                if (_presenter.loading)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_presenter.error != null)
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        Text(_presenter.error!),
                        TextButton(
                          onPressed: _reload,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                else if (results.isEmpty)
                  const SliverToBoxAdapter(
                    child: Text(
                      'No jobs match. Try clearing filters or changing your job title.',
                    ),
                  )
                else
                  SliverList.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final job = results[index];
                      return JobCard(
                        job: job,
                        actions: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Checkbox(
                                value: job.isSaved,
                                semanticLabel: 'Save ${job.jobName}',
                                onChanged: _busy.contains(job.id)
                                    ? null
                                    : (_) async {
                                        if (job.isSaved) {
                                          await _remove(job);
                                        } else {
                                          await showJobAppointment(
                                            context,
                                            _presenter,
                                            job,
                                          );
                                        }
                                      },
                              ),
                              Text(job.isSaved ? 'Saved' : 'Save job'),
                            ],
                          ),
                          if (job.isSaved)
                            TextButton.icon(
                              onPressed: _busy.contains(job.id)
                                  ? null
                                  : () => showJobAppointment(
                                      context,
                                      _presenter,
                                      job,
                                    ),
                              icon: const Icon(Icons.calendar_month),
                              label: const Text('Schedule interview'),
                            ),
                        ],
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
