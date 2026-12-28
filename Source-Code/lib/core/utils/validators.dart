/// Reusable form field validators for inventory forms.
class Validators {
  const Validators._();

  static String? requiredText(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  static String? nonNegativeInt(String? value, {String label = 'Quantity'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null) {
      return 'Enter a whole number';
    }
    if (parsed < 0) {
      return '$label cannot be negative';
    }
    return null;
  }

  static String? positiveInt(String? value, {String label = 'Amount'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a number greater than 0';
    }
    return null;
  }

  static String? nonNegativeDouble(String? value, {String label = 'Price'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null) {
      return 'Enter a valid amount';
    }
    if (parsed < 0) {
      return '$label cannot be negative';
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
