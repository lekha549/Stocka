/// Reusable form field validators for inventory forms.
class Validators {
  const Validators._();

  static String? requiredText(
    String? value, {
    String label = 'This field',
    int minLength = 1,
    int maxLength = 80,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$label is required';
    }
    if (trimmed.length < minLength) {
      return '$label must be at least $minLength characters';
    }
    if (trimmed.length > maxLength) {
      return '$label must be $maxLength characters or fewer';
    }
    return null;
  }

  static String? sku(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'SKU is required';
    }
    if (trimmed.length < 2) {
      return 'SKU must be at least 2 characters';
    }
    if (trimmed.length > 32) {
      return 'SKU must be 32 characters or fewer';
    }
    final pattern = RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]*$');
    if (!pattern.hasMatch(trimmed)) {
      return 'SKU may use letters, numbers, . _ -';
    }
    return null;
  }

  static String? personName(String? value, {String label = 'Full name'}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$label is required';
    }
    if (trimmed.length < 2) {
      return '$label must be at least 2 characters';
    }
    if (trimmed.length > 60) {
      return '$label must be 60 characters or fewer';
    }
    final pattern = RegExp(r"^[A-Za-z][A-Za-z .'-]*$");
    if (!pattern.hasMatch(trimmed)) {
      return '$label contains invalid characters';
    }
    return null;
  }

  static String? nonNegativeInt(
    String? value, {
    String label = 'Quantity',
    int max = 1000000,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$label is required';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a whole number';
    }
    if (parsed < 0) {
      return '$label cannot be negative';
    }
    if (parsed > max) {
      return '$label cannot exceed $max';
    }
    return null;
  }

  static String? positiveInt(
    String? value, {
    String label = 'Amount',
    int max = 1000000,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$label is required';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a whole number';
    }
    if (parsed <= 0) {
      return 'Enter a number greater than 0';
    }
    if (parsed > max) {
      return '$label cannot exceed $max';
    }
    return null;
  }

  static String? nonNegativeDouble(
    String? value, {
    String label = 'Price',
    double max = 1000000,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$label is required';
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a valid amount';
    }
    if (parsed < 0) {
      return '$label cannot be negative';
    }
    if (parsed > max) {
      return '$label cannot exceed ${max.toStringAsFixed(0)}';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email address is required';
    }
    final emailPattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]{2,}$');
    if (!emailPattern.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? value, {int minLength = 6}) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Password is required';
    }
    if (raw.length < minLength) {
      return 'Password must be at least $minLength characters';
    }
    return null;
  }

  static String? phone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Phone number is required';
    }
    final digitsOnly = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 10 || digitsOnly.length > 15) {
      return 'Enter a valid phone number (10–15 digits)';
    }
    return null;
  }
}
