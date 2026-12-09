class SalaryParser {
  static double? parseSalary(String? salaryText) {
    if (salaryText == null) return null;

    var salary = salaryText.trim();

    if (salary.isEmpty) return null;

    // Remove estimate labels from the dataset
    salary = salary
        .replaceAll(RegExp(r'\(.*?\)'), '')
        .replaceAll('\u00A0', ' ')
        .trim();

    // Remove formatting
    var cleaned = salary
        .replaceAll('\$', '')
        .replaceAll(',', '')
        .replaceAll(' ', '')
        .toUpperCase();

    // Ignore hourly salaries for now
    if (salary.toLowerCase().contains('hour')) {
      return null;
    }

    // Example:
    // 80K-120K
    if (cleaned.contains('-')) {
      final parts = cleaned.split('-');

      if (parts.length != 2) {
        return null;
      }

      final low = _parseValue(parts[0]);
      final high = _parseValue(parts[1]);

      if (low == null || high == null) {
        return null;
      }

      return (low + high) / 2;
    }
    // Handle a single salary
    return _parseValue(cleaned);
  }

  static double? _parseValue(String value) {
    value = value.trim().toUpperCase();

    if (value.endsWith('K')) {
      final number = double.tryParse(
        value.substring(0, value.length - 1),
      );

      if (number == null) return null;

      return number * 1000;
    }

    return double.tryParse(value);
  }
}