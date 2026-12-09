import '../models/salary_job_model.dart';
import '../services/salary_csv_service.dart';

class CityComparisonPresenter {
  List<SalaryJob> _jobs = [];

  Future<void> loadData() async {
    _jobs = await SalaryCsvService.loadJobs();
  }

  List<SalaryJob> searchByJobTitle(String query) {
    final normalizedQuery = query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) {
      return [];
    }

    return _jobs.where((job) {
      return job.jobTitle
          .toLowerCase()
          .contains(normalizedQuery);
    }).toList();
  }

  Map<String, double> averageSalaryByCity(
    String jobTitle,
  ) {
    final normalizedTitle =
        jobTitle.trim().toLowerCase();

    final matchingJobs = _jobs.where((job) {
      return job.jobTitle
          .toLowerCase()
          .contains(normalizedTitle);
    });

    final salaryTotals = <String, double>{};
    final salaryCounts = <String, int>{};

    for (final job in matchingJobs) {
      salaryTotals.update(
        job.location,
        (total) => total + job.salary,
        ifAbsent: () => job.salary,
      );

      salaryCounts.update(
        job.location,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }

    final averages = <String, double>{};

    for (final city in salaryTotals.keys) {
      averages[city] =
          salaryTotals[city]! / salaryCounts[city]!;
    }

    return averages;
  }

  MapEntry<String, double>? highestPayingCity(
    String jobTitle,
  ) {
    final averages = averageSalaryByCity(jobTitle);

    if (averages.isEmpty) {
      return null;
    }

    return averages.entries.reduce(
      (current, next) =>
          next.value > current.value ? next : current,
    );
  }
}