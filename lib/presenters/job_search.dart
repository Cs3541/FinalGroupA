import '../models/job_search.dart';

import 'package:csv/csv.dart';
import 'package:flutter/services.dart' show rootBundle;

class JobSearchPresenter {
  final List<SearchableJob> _jobs = [];

  // grabs all the jobs from the csv and converts them into SearchableJobs
  // hopefully ~900 instances isn't that bad on memory
  Future<void> loadJobs() async {
    final String rawCsv = await rootBundle.loadString(
      'assets/Software Engineer Salaries.csv',
    );

    // each row will become its first class (except the first one waffle that one)
    List<List<dynamic>> rows = const CsvToListConverter().convert(rawCsv);

    // DELETE THIS WHEN ANNIE CLEANS THE DATA
    rows.removeAt(0);

    int currentRow = 0;

    for (List<dynamic> row in rows) {
      SearchableJob job = SearchableJob(
        jobName: row.elementAt(0),
        companyScore: double.parse((row.elementAt(1))),
        companyName: row.elementAt(2),
        location: row.elementAt(3),
        daySincePosted: row.elementAt(4),
        salary: row.elementAt(5),
        // BUG: should eventually be fetched from database
        isSaved: false,
        index: currentRow,
      );
      _jobs.add(job);
      currentRow += 1;
    }
  }

  List<SearchableJob> getJobs() {
    return _jobs;
  }

  // unimplemented for now
  Future<void> toggleSaved(int index) async {}
}
