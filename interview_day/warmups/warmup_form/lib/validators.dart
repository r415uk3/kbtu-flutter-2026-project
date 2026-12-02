String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Enter an email';
  }
  if (!value.contains('@')) {
    return 'Email must contain @';
  }
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) {
    return 'Enter a password';
  }
  if (value.length < 6) {
    return 'At least 6 characters';
  }
  return null;
}
