import 'package:flutter/material.dart';

import '../models/job_search.dart';

Future<JobFilters?> showJobFilters(
  BuildContext context, {
  required JobDataset dataset,
  required List<SearchableJob> jobs,
  required JobFilters filters,
}) => showModalBottomSheet<JobFilters>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) =>
      _JobFiltersSheet(dataset: dataset, jobs: jobs, filters: filters),
);

class _JobFiltersSheet extends StatefulWidget {
  const _JobFiltersSheet({
    required this.dataset,
    required this.jobs,
    required this.filters,
  });
  final JobDataset dataset;
  final List<SearchableJob> jobs;
  final JobFilters filters;
  @override
  State<_JobFiltersSheet> createState() => _JobFiltersSheetState();
}

class _JobFiltersSheetState extends State<_JobFiltersSheet> {
  late JobFilters _filters = widget.filters.copy();

  Widget _dropdown(
    String label,
    String? value,
    String Function(SearchableJob) field,
    ValueChanged<String?> change,
  ) {
    final options =
        widget.jobs
            .where((job) => job.dataset == widget.dataset)
            .map(field)
            .where((v) => v.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        key: ValueKey('$label:$value'),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: [
          const DropdownMenuItem(value: '', child: Text('Any')),
          ...options.map(
            (option) => DropdownMenuItem(
              value: option,
              child: Text(option, overflow: TextOverflow.ellipsis),
            ),
          ),
        ],
        onChanged: (selected) =>
            setState(() => change(selected == '' ? null : selected)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    heightFactor: .9,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Filter ${widget.dataset == JobDataset.ai ? 'AI careers' : 'software jobs'}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: [
                _dropdown(
                  widget.dataset == JobDataset.ai
                      ? 'Country / region'
                      : 'Location / region',
                  _filters.location,
                  (j) => j.location,
                  (v) => _filters.location = v,
                ),
                if (widget.dataset == JobDataset.ai) ...[
                  _dropdown(
                    'Experience level',
                    _filters.experience,
                    (j) => j.experience,
                    (v) => _filters.experience = v,
                  ),
                  _dropdown(
                    'Education',
                    _filters.education,
                    (j) => j.education,
                    (v) => _filters.education = v,
                  ),
                  _dropdown(
                    'Dataset year',
                    _filters.year,
                    (j) => j.year,
                    (v) => _filters.year = v,
                  ),
                  _dropdown(
                    'Primary skill',
                    _filters.primarySkill,
                    (j) => j.primarySkill,
                    (v) => _filters.primarySkill = v,
                  ),
                  _dropdown(
                    'AI risk',
                    _filters.aiRisk,
                    (j) => j.aiRisk,
                    (v) => _filters.aiRisk = v,
                  ),
                ],
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Saved jobs only'),
                  value: _filters.savedOnly,
                  onChanged: (value) =>
                      setState(() => _filters.savedOnly = value ?? false),
                ),
              ],
            ),
          ),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton(
                onPressed: () => setState(() => _filters = JobFilters()),
                child: const Text('Reset filters'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, _filters),
                child: const Text('Apply filters'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
