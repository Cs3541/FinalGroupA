import '../models/job_search.dart';

import 'package:csv/csv.dart';
import 'package:flutter/services.dart' show rootBundle;

class JobSearchPresenter {
  // should contain all jobs loaded from the dataset
  List<SearchableJob> jobs = [];

  // grabs all the jobs from the csv and converts them into SearchableJobs
  // hopefully ~900 instances isn't that bad on memory
  Future<void> loadJobs() async {
    final String rawCsv = await rootBundle.loadString(
      'assets/Software Engineer Salaries.csv',
    );

    // each row will become its first class (except the first one waffle that one)
    List<List<dynamic>> rows = const CsvToListConverter().convert(
      rawCsv,
      eol: "\n",
    );

    // DELETE THIS WHEN ANNIE CLEANS THE DATA
    rows.removeAt(0);

    int currentRow = 0;

    jobs.clear();

    for (List<dynamic> row in rows) {
      try {
        // without this, the code blows up :)
        double score = double.tryParse(row.elementAt(1).toString().trim()) ?? 0;
        jobs.add(
          SearchableJob(
            companyName: row.elementAt(0),
            companyScore: score,
            jobName: row.elementAt(2),
            location: row.elementAt(3),
            daySincePosted: row.elementAt(4),
            salary: row.elementAt(5),
            // BUG: should eventually be fetched from database
            isSaved: false,
            index: currentRow,
          ),
        );
      } catch (e, stackTrace) {
        print("Error processing row $currentRow: $e");
        print(stackTrace);
      } finally {
        currentRow += 1;
      }
    }
  }

  List<SearchableJob> getJobs() {
    return jobs;
  }

  // BUG: not fully implemented for now
  Future<void> toggleSaved(int index, bool isSaved) async {
    await SearchableJob.toggleSaved(index, isSaved);
    jobs.firstWhere((test) => test.index == index).isSaved = isSaved;
  }
}
