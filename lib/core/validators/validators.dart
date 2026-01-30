import '../errors/exceptions.dart';

/// Input validators
class Validators {
  Validators._();

  /// Validate username (non-empty, min 3 chars)
  static String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      throw const ValidationException(message: 'Username is required');
    }
    if (value.length < 3) {
      throw const ValidationException(
        message: 'Username must be at least 3 characters',
      );
    }
    return value;
  }

  /// Validate password (non-empty, min 6 chars)
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      throw const ValidationException(message: 'Password is required');
    }
    if (value.length < 6) {
      throw const ValidationException(
        message: 'Password must be at least 6 characters',
      );
    }
    return value;
  }

  /// Validate todo title (non-empty, max 200 chars)
  static String? validateTodoTitle(String? value) {
    if (value == null || value.isEmpty) {
      throw const ValidationException(message: 'Task title is required');
    }
    if (value.length > 200) {
      throw const ValidationException(
        message: 'Task title must be less than 200 characters',
      );
    }
    return value;
  }

  /// Safe validation wrapper that returns null on exception
  static String? safeValidate(Function() validator) {
    try {
      return validator();
    } on ValidationException {
      return null;
    }
  }
}
