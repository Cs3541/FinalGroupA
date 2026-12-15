import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/job_search.dart';
import '../notifications/local_notifications.dart';

import 'package:csv/csv.dart';
import 'package:flutter/services.dart' show rootBundle;

class JobSearchPresenter {
  // should contain all jobs loaded from the dataset
  List<SearchableJob> jobs = [];
  // grabs ALL doc data from savedJobs and puts it here, then runs local checks
  // because ~900 database calls does NOT play nice
  Map<String, Map<String, dynamic>>? savedDocData;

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
    // cleanup for the iterator
    int currentRow = 0;
    jobs.clear();

    // fetches EVERYTHING from the database doc
    savedDocData = await SearchableJob.getSavedJobData();

    for (List<dynamic> row in rows) {
      try {
        // without this, the code blows up :)
        double score = double.tryParse(row.elementAt(1).toString().trim()) ?? 0;
        // these 3 fields are fetched from database, so long as the database has an entry for it
        bool isSaved = await SearchableJob.isJobSaved(currentRow, savedDocData);
        DateTime? interviewDate;
        String? confidenceLevel;
        // if the job is saved, it might have database entries
        if (isSaved) {
          interviewDate = await SearchableJob.getInterviewDate(
            currentRow,
            savedDocData,
          );
          confidenceLevel = await SearchableJob.getConfidenceLevel(
            currentRow,
            savedDocData,
          );
        }
        // otherwise default to regular values to prevent unneccesary method calls
        else {
          interviewDate = null;
          confidenceLevel = null;
        }

        jobs.add(
          SearchableJob(
            companyName: row.elementAt(0),
            jobName: row.elementAt(1),
            location: row.elementAt(2),
            salary: row.elementAt(3),
            isSaved: isSaved,
            index: currentRow,
            interviewDate: interviewDate,
            confidenceLevel: confidenceLevel,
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

  Future<void> toggleSaved(int index, bool isSaved) async {
    await SearchableJob.toggleSaved(index, isSaved);
    jobs.firstWhere((test) => test.index == index).isSaved = isSaved;
  }

  Future<void> editInterviewDate(int index, DateTime interviewDate) async {
    await SearchableJob.editInterviewDate(index, interviewDate);
    final job = jobs.firstWhere((test) => test.index == index);
    job.interviewDate = interviewDate;

    final notificationId = 10000 + index;
    if (interviewDate.isAfter(DateTime.now())) {
    await scheduleReminder(id: notificationId, kind: NotificationKind.interviewTimes, when: interviewDate, title: "Interview Reminder", body: 'You have an interview with ${job.companyName} today!');
    } else {
    await cancelReminder(notificationId);
    }
  }

  Future<void> editConfidenceLevel(int index, String confidenceLevel) async {
    await SearchableJob.editConfidenceLevel(index, confidenceLevel);
    jobs.firstWhere((test) => test.index == index).confidenceLevel =
        confidenceLevel;
  }
}
