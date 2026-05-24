class InputValidator {
  // Private constructor to prevent instantiation
  InputValidator._();

  // Username validation
  static String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter username';
    }

    if (value.length < 3) {
      return 'Username must be at least 3 characters';
    }

    if (value.length > 20) {
      return 'Username must be less than 20 characters';
    }

    return null;
  }

  // Password validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter password';
    }

    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }

    if (value.length > 128) {
      return 'Password must be less than 128 characters';
    }

    return null;
  }

  // Strong password validation (for registration/password change)
  static String? validateStrongPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter password';
    }

    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }

    if (value.length > 128) {
      return 'Password must be less than 128 characters';
    }

    // Check for at least one uppercase letter
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }

    // Check for at least one lowercase letter
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Password must contain at least one lowercase letter';
    }

    // Check for at least one digit
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password must contain at least one number';
    }

    // Check for at least one special character
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) {
      return 'Password must contain at least one special character';
    }

    return null;
  }

  // Confirm password validation
  static String? validateConfirmPassword(
      String? value, String originalPassword) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != originalPassword) {
      return 'Passwords do not match';
    }

    return null;
  }

  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter email address';
    }

    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(value)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  // Phone number validation (basic)
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter phone number';
    }

    // Remove all non-digit characters
    String cleaned = value.replaceAll(RegExp(r'[^\d]'), '');

    if (cleaned.length < 10) {
      return 'Phone number must be at least 10 digits';
    }

    if (cleaned.length > 15) {
      return 'Phone number must be less than 15 digits';
    }

    return null;
  }

  // Name validation (first name, last name, etc.)
  static String? validateName(String? value, {String fieldName = 'Name'}) {
    if (value == null || value.isEmpty) {
      return 'Please enter $fieldName';
    }

    if (value.length < 2) {
      return '$fieldName must be at least 2 characters';
    }

    if (value.length > 50) {
      return '$fieldName must be less than 50 characters';
    }

    // Check for valid characters (letters, spaces, hyphens, apostrophes)
    if (!RegExp(r"^[a-zA-Z\s\-']+$").hasMatch(value)) {
      return '$fieldName can only contain letters, spaces, hyphens, and apostrophes';
    }

    return null;
  }

  // Vehicle identification number validation
  static String? validateVIN(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter VIN';
    }

    // Remove spaces and convert to uppercase
    String cleaned = value.replaceAll(RegExp(r'\s'), '').toUpperCase();

    if (cleaned.length != 17) {
      return 'VIN must be exactly 17 characters';
    }

    // Check for valid VIN characters (no I, O, Q)
    if (!RegExp(r'^[A-HJ-NPR-Z0-9]{17}$').hasMatch(cleaned)) {
      return 'VIN contains invalid characters';
    }

    return null;
  }

  // License plate validation (basic)
  static String? validateLicensePlate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter license plate';
    }

    if (value.length < 2) {
      return 'License plate must be at least 2 characters';
    }

    if (value.length > 10) {
      return 'License plate must be less than 10 characters';
    }

    // Check for valid characters (alphanumeric, spaces, hyphens)
    if (!RegExp(r'^[a-zA-Z0-9\s\-]+$').hasMatch(value)) {
      return 'License plate can only contain letters, numbers, spaces, and hyphens';
    }

    return null;
  }

  // General text field validation
  static String? validateRequired(String? value, {String fieldName = 'Field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // Numeric validation
  static String? validateNumeric(String? value, {String fieldName = 'Field'}) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }

    if (double.tryParse(value) == null) {
      return '$fieldName must be a valid number';
    }

    return null;
  }

  // Range validation for numeric values
  static String? validateNumericRange(
    String? value, {
    required double min,
    required double max,
    String fieldName = 'Field',
  }) {
    String? numericValidation = validateNumeric(value, fieldName: fieldName);
    if (numericValidation != null) return numericValidation;

    double numValue = double.parse(value!);

    if (numValue < min || numValue > max) {
      return '$fieldName must be between $min and $max';
    }

    return null;
  }

  // Date validation (basic format check)
  static String? validateDate(String? value, {String fieldName = 'Date'}) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }

    try {
      DateTime.parse(value);
      return null;
    } catch (e) {
      return 'Please enter a valid $fieldName';
    }
  }

  // URL validation
  static String? validateURL(String? value, {String fieldName = 'URL'}) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }

    if (!RegExp(r'^https?:\/\/[^\s/$.?#].[^\s]*$').hasMatch(value)) {
      return 'Please enter a valid $fieldName';
    }

    return null;
  }
}
