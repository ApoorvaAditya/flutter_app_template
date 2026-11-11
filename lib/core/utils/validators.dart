/// Pure validation functions used across the domain layer.
/// These functions are stateless and side-effect free.

/// Validates an email address format
bool isValidEmail(String email) {
  const pattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  return RegExp(pattern).hasMatch(email.trim());
}

/// Validates password strength
bool isValidPassword(String password) {
  if (password.length < 8) return false;
  if (!RegExp(r'[A-Z]').hasMatch(password)) return false;
  if (!RegExp(r'[a-z]').hasMatch(password)) return false;
  if (!RegExp(r'[0-9]').hasMatch(password)) return false;
  return true;
}

/// Validates a phone number format (basic)
bool isValidPhoneNumber(String phoneNumber) {
  const pattern = r'^\+?[1-9]\d{1,14}$';
  return RegExp(pattern).hasMatch(phoneNumber.trim());
}

/// Validates that a string is not empty or whitespace
bool isNonEmptyString(String input) {
  return input.trim().isNotEmpty;
}

/// Validates a UUID format
bool isValidUuid(String uuid) {
  const pattern = r'^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$';
  return RegExp(pattern).hasMatch(uuid.toLowerCase());
}
