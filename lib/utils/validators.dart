class FormValidator {
  /// --- Regular Expressions ---
  ///
  /// Regular expression for validating emails.
  static final RegExp _emailRegExp = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  /// Regular expression for validating phone numbers (simple 10-digit US format).
  static final RegExp _phoneRegExp = RegExp(r'^\d{10}$');

  /// --- Validation Methods ---

  /// Validates that a string is not null or empty.
  ///
  /// [value] - The string to validate.
  /// [message] - The optional custom error message.
  /// Returns `null` if the value is valid, otherwise returns the error message.
  static String? validateNotEmpty(
    String? value, {
    String message = 'This field cannot be empty',
  }) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  /// Validates an email address.
  ///
  /// [value] - The email string to validate.
  /// Returns `null` if the email is valid, otherwise returns an error message.
  static String? validateEmail(String? value) {
    final notEmpty = validateNotEmpty(
      value,
      message: 'Please enter an email address',
    );
    if (notEmpty != null) {
      return notEmpty;
    }
    if (!_emailRegExp.hasMatch(value!)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  /// Validates a simple password (minimum length).
  ///
  /// [value] - The password string to validate.
  /// [minLength] - The minimum required length for the password.
  /// Returns `null` if the password is valid, otherwise returns an error message.
  static String? validatePasswordSimple(String? value, {int minLength = 8}) {
    final notEmpty = validateNotEmpty(
      value,
      message: 'Please enter a password',
    );
    if (notEmpty != null) {
      return notEmpty;
    }
    if (value!.length < minLength) {
      return 'Password must be at least $minLength characters long';
    }
    return null;
  }

  /// Validates a more complex password.
  ///
  /// Checks for minimum length, one uppercase letter, one lowercase letter,
  /// one digit, and one special character.
  /// [value] - The password string to validate.
  /// [minLength] - The minimum required length for the password.
  /// Returns `null` if the password is valid, otherwise returns the first validation error.
  static String? validatePasswordComplex(String? value, {int minLength = 8}) {
    final notEmpty = validateNotEmpty(
      value,
      message: 'Please enter a password',
    );
    if (notEmpty != null) {
      return notEmpty;
    }
    if (value!.length < minLength) {
      return 'Password must be at least $minLength characters long.';
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter.';
    }
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter.';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number.';
    }
    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'Password must contain at least one special character.';
    }
    return null;
  }

  /// Validates that the confirm password matches the original password.
  ///
  /// [confirmPassword] - The confirmation password string.
  /// [originalPassword] - The original password string to match against.
  /// Returns `null` if they match, otherwise returns an error message.
  static String? validateConfirmPassword(
    String? confirmPassword,
    String? originalPassword,
  ) {
    final notEmpty = validateNotEmpty(
      confirmPassword,
      message: 'Please confirm your password',
    );
    if (notEmpty != null) {
      return notEmpty;
    }
    if (confirmPassword != originalPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Validates a full name.
  ///
  /// Checks that the name is not empty and contains at least two words.
  /// [value] - The full name string to validate.
  /// Returns `null` if valid, otherwise returns an error message.
  static String? validateFullName(String? value) {
    final notEmpty = validateNotEmpty(
      value,
      message: 'Please enter your full name',
    );
    if (notEmpty != null) {
      return notEmpty;
    }
    // A simple check for at least two words
    if (value!.trim().split(' ').length < 2) {
      return 'Please enter both your first and last name';
    }
    return null;
  }

  /// Validates that a string contains only numeric characters.
  ///
  /// [value] - The string to validate.
  /// [message] - The optional custom error message.
  /// Returns `null` if valid, otherwise returns an error message.
  static String? validateNumeric(
    String? value, {
    String message = 'Please enter a valid number',
  }) {
    final notEmpty = validateNotEmpty(value, message: 'Please enter a number');
    if (notEmpty != null) {
      return notEmpty;
    }
    if (double.tryParse(value!) == null) {
      return message;
    }
    return null;
  }

  /// Validates a phone number (simple US format).
  ///
  /// [value] - The phone number string to validate.
  /// Returns `null` if valid, otherwise returns an error message.
  static String? validatePhone(String? value) {
    final notEmpty = validateNotEmpty(
      value,
      message: 'Please enter a phone number',
    );
    if (notEmpty != null) {
      return notEmpty;
    }
    // Removes common characters to check for 10 digits
    final numericValue = value!.replaceAll(RegExp(r'[\s()-]'), '');
    if (!_phoneRegExp.hasMatch(numericValue)) {
      return 'Please enter a valid 10-digit phone number';
    }
    return null;
  }
}
