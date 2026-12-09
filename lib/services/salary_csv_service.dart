import 'package:csv/csv.dart';
import 'package:flutter/services.dart';

import '../models/salary_job_model.dart';
import 'salary_parser.dart';

class SalaryCsvService {
  static Future<List<SalaryJob>> loadJobs() async {
    final rawCsv = await rootBundle.loadString(
      'assets/Software Engineer Salaries.csv',
    );

    final rows = const CsvToListConverter(
      shouldParseNumbers: false,
      eol: '\n',
    ).convert(rawCsv);

    if (rows.isEmpty) {
      return [];
    }

    final headers = rows.first
        .map(
          (value) =>
              value.toString().trim().toLowerCase(),
        )
        .toList();

    final companyIndex = headers.indexOf('company');
    final jobTitleIndex = headers.indexOf('job title');
    final locationIndex = headers.indexOf('location');
    final salaryIndex = headers.indexOf('salary');

    if (companyIndex == -1 ||
        jobTitleIndex == -1 ||
        locationIndex == -1 ||
        salaryIndex == -1) {
      throw Exception(
        'Required CSV columns are missing. Found: $headers',
      );
    }

    final jobs = <SalaryJob>[];

    for (int i = 1; i < rows.length; i++) {
      final row = rows[i];

      if (row.length <= salaryIndex ||
          row.length <= locationIndex ||
          row.length <= jobTitleIndex ||
          row.length <= companyIndex) {
        continue;
      }

      final company =
          row[companyIndex].toString().trim();

      final jobTitle =
          row[jobTitleIndex].toString().trim();

      final location =
          row[locationIndex].toString().trim();

      final salaryText =
          row[salaryIndex].toString().trim();

      if (jobTitle.isEmpty ||
          location.isEmpty ||
          salaryText.isEmpty) {
        continue;
      }

      final lowerLocation =
          location.toLowerCase();

      if (lowerLocation == 'remote' ||
          lowerLocation == 'united states') {
        continue;
      }

      final normalizedSalary =
          SalaryParser.parseSalary(salaryText);

      if (normalizedSalary == null) {
        continue;
      }

      jobs.add(
        SalaryJob(
          company: company,
          jobTitle: jobTitle,
          location: location,
          salary: normalizedSalary,
        ),
      );
    }

    return jobs;
  }
}