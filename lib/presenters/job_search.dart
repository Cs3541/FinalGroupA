import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/job_search.dart';
import '../models/practice.dart';
import '../notifications/local_notifications.dart';

class JobSearchPresenter extends ChangeNotifier {
  JobSearchPresenter({SavedJobRepository? repository, AssetBundle? bundle})
    : _repository = repository ?? SavedJobRepository(),
      _bundle = bundle ?? rootBundle;
  final SavedJobRepository _repository;
  final AssetBundle _bundle;
  StreamSubscription<Map<String, Map<String, dynamic>>>? _subscription;
  List<SearchableJob> jobs = [];
  bool loading = true;
  String? error;
  bool _disposed = false;
  int _generation = 0;

  static List<SearchableJob> parseJobs(String csv, JobDataset dataset) {
    final rows = const CsvToListConverter(shouldParseNumbers: false)
        .convert(csv.replaceAll('\r\n', '\n'), eol: '\n');
    if (rows.isEmpty) return [];
    final headers = rows.first.map((v) => v.toString().trim()).toList();
    String cell(List<dynamic> row, String name) {
      final index = headers.indexOf(name);
      return index < 0 || index >= row.length
          ? ''
          : row[index].toString().trim();
    }

    final result = <SearchableJob>[];
    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (dataset == JobDataset.software) {
        final values = [
          'Company',
          'Job Title',
          'Location',
          'Salary',
        ].map((h) => cell(row, h)).toList();
        if (values.any((v) => v.isEmpty)) continue;
        result.add(
          SearchableJob(
            companyName: values[0],
            jobName: values[1],
            location: values[2],
            salary: values[3],
            index: i - 1,
          ),
        );
      } else {
        final title = cell(row, 'job_title');
        final country = cell(row, 'country');
        final experience = cell(row, 'experience_level');
        final education = cell(row, 'education_level');
        final year = cell(row, 'year');
        final salary = double.tryParse(cell(row, 'salary'));
        if ([
              title,
              country,
              experience,
              education,
              year,
            ].any((v) => v.isEmpty) ||
            salary == null ||
            !salary.isFinite ||
            salary < 0) {
          continue;
        }
        result.add(
          SearchableJob(
            jobName: title,
            companyName: '',
            location: country,
            salary: '\$${salary.toStringAsFixed(2)}',
            index: i - 1,
            dataset: dataset,
            experience: experience,
            education: education,
            year: year,
            primarySkill: cell(row, 'primary_skill'),
            aiRisk: cell(row, 'ai_risk_category'),
          ),
        );
      }
    }
    return result;
  }

  Future<void> loadJobs() async {
    // A healthy live subscription already keeps tab revisits up to date.
    if (_subscription != null && error == null) return;
    final generation = ++_generation;
    loading = true;
    error = null;
    notifyListeners();
    await _subscription?.cancel();
    try {
      if (jobs.isEmpty) {
        final csvs = await Future.wait([
          _bundle.loadString('assets/Software Engineer Salaries.csv'),
          _bundle.loadString('assets/Future of Jobs AI Dataset.csv'),
        ]);
        if (_disposed || generation != _generation) return;
        jobs = [
          ...parseJobs(csvs[0], JobDataset.software),
          ...parseJobs(csvs[1], JobDataset.ai),
        ];
      }
      if (_disposed || generation != _generation) return;
      _subscription = _repository.watch().listen((saved) {
        if (_disposed || generation != _generation) return;
        for (final job in jobs) {
          final data = saved[job.id];
          job.isSaved = data?['isSaved'] == true;
          job.interviewDate = (data?['interviewDate'] as Timestamp?)?.toDate();
          job.interviewCompany = data?['interviewCompany'] as String?;
          job.practice = PracticeSettings.read(data?['practice']);
          job.confidenceLevel = data?['confidenceLevel'] as String?;
        }
        loading = false;
        error = null;
        notifyListeners();
      }, onError: (Object failure) => _failed(generation));
    } catch (_) {
      _failed(generation);
    }
  }

  void _failed(int generation) {
    if (_disposed || generation != _generation) return;
    loading = false;
    error = 'Could not load jobs and saved status. Please try again.';
    notifyListeners();
  }

  int _notificationId(SearchableJob job) {
    return 10000 + (job.index * 2) + (job.isAi ? 1 : 0);
  }
  List<SearchableJob> search(
    JobDataset dataset,
    String query, {
    JobFilters? filters,
  }) => jobs
      .where(
        (job) =>
            job.dataset == dataset &&
            (filters == null || filters.matches(job)) &&
            job.jobName.toLowerCase().contains(query.trim().toLowerCase()),
      )
      .toList();

  Future<void> save(
    SearchableJob job, {
    DateTime? appointment,
    String? company,
    String? confidence,
    PracticeSettings? practice,
  }) async {
    await _repository.save(
      job,
      appointment: appointment,
      company: company,
      confidence: confidence,
      practice: practice,
    );
    if (appointment == null) return;
    final notificationId = _notificationId(job);
    final when = appointment.subtract(const Duration(hours: 1));
    if (!when.isAfter(DateTime.now())) {
      await cancelReminder(notificationId);
      return;
    }
    await scheduleReminder(
      id: notificationId,
      kind: NotificationKind.interviewTimes,
      when: when,
      title: 'Interview reminder',
      body: 'You have an interview with ${company ?? job.companyName} today!',
    );
  }

  Future<void> remove(SearchableJob job) async { 
    await _repository.remove(job);
    await cancelReminder(_notificationId(job));
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _subscription?.cancel();
    super.dispose();
  }
}
