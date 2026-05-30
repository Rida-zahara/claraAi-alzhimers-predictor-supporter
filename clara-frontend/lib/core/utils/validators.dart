class Validators {
  static String? age(String? value) {
    if (value == null || value.trim().isEmpty) return 'Age is required';
    final n = double.tryParse(value);
    if (n == null) return 'Enter a valid number';
    if (n < 0 || n > 120) return 'Age must be 0–120';
    return null;
  }

  static String? mmse(String? value) {
    if (value == null || value.trim().isEmpty) return 'MMSE is required';
    final n = double.tryParse(value);
    if (n == null) return 'Enter a valid number';
    if (n < 0 || n > 30) return 'MMSE must be 0–30';
    return null;
  }

  static String? cdr(String? value) {
    if (value == null || value.trim().isEmpty) return 'CDR is required';
    final n = double.tryParse(value);
    if (n == null) return 'Enter a valid number';
    if (![0.0, 0.5, 1.0, 2.0, 3.0].contains(n)) {
      return 'CDR: 0, 0.5, 1, 2, or 3';
    }
    return null;
  }

  static String? optionalDouble(String? value, {double? min, double? max}) {
    if (value == null || value.trim().isEmpty) return null;
    final n = double.tryParse(value);
    if (n == null) return 'Enter a valid number';
    if (min != null && n < min) return 'Must be ≥ $min';
    if (max != null && n > max) return 'Must be ≤ $max';
    return null;
  }
}
