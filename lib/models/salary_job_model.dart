class SalaryJob {
  const SalaryJob({
    required this.company,
    required this.jobTitle,
    required this.location,
    required this.salary,
  });

  final String company;
  final String jobTitle;
  final String location;

  // Comparable annual salary value
  final double salary;
}