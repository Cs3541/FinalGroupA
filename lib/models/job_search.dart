class SearchableJob {
  final String jobName;
  // probably gonna go unused but ya never know
  final double companyScore;
  final String companyName;
  final String location;
  // probably also gonna go unused
  final String daySincePosted;
  // because the csv provides an estimated salary range, a String makes most sense, even if it looks dumb interally
  final String salary;

  SearchableJob({
    required this.jobName,
    required this.companyScore,
    required this.companyName,
    required this.location,
    required this.daySincePosted,
    required this.salary,
  });
}
