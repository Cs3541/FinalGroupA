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

  String getState(String location) {
    final parts = location.split(',');

    if (parts.length < 2) {
      return '';
    }

    return parts.last.trim();
  }

  List<String> availableStates(
    Map<String, double> cityAverages,
  ) {
    final states = cityAverages.keys
        .map(getState)
        .where((state) => state.isNotEmpty)
        .toSet()
        .toList();

    states.sort();

    return states;
  }

  List<MapEntry<String, double>> filterAndSortResults({
    required Map<String, double> cityAverages,
    required String? state,
    required bool highToLow,
  }) {
    var results = cityAverages.entries.toList();

    if (state != null) {
      results = results.where((entry) {
        return getState(entry.key) == state;
      }).toList();
    }

    results.sort(
      highToLow
          ? (a, b) => b.value.compareTo(a.value)
          : (a, b) => a.value.compareTo(b.value),
    );

    return results;
  }
}