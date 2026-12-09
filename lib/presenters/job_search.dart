import '../models/job_search.dart';

import 'package:flutter/services.dart' show rootBundle;

Future<String> loadConfig() async {
  return await rootBundle.loadString(
    'assets/datasets/Software Engineer Salaries.csv',
  );
}

class JobSearchPresenter {
  final List<SearchableJob> _jobs = [];

  // grabs all the jobs from the csv and converts them into SearchableJobs
  // hopefully ~900 instances isn't that bad on memory
  Future<void> loadJobs() async {
    final String rawCsv = await rootBundle.loadString(
      'assets/datasets/Software Engineer Salaries.csv',
    );
  }
}
