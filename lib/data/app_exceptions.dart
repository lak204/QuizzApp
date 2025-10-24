/// Base exception class for application-specific errors
abstract class AppException implements Exception {
  final String message;
  final int? code;

  const AppException(this.message, {this.code});

  @override
  String toString() => 'AppException: $message';
}

/// Network-related exceptions
class NetworkException extends AppException {
  const NetworkException(super.message, {super.code});
}

/// Server-related exceptions
class ServerException extends AppException {
  const ServerException(super.message, {super.code});
}

/// Database-related exceptions
class DatabaseException extends AppException {
  const DatabaseException(super.message, {super.code});
}

/// File-related exceptions
class FileException extends AppException {
  const FileException(super.message, {super.code});
}

/// Validation-related exceptions
class ValidationException extends AppException {
  const ValidationException(super.message, {super.code});
}

/// Authentication-related exceptions
class AuthException extends AppException {
  const AuthException(super.message, {super.code});
}

/// Permission-related exceptions
class PermissionException extends AppException {
  const PermissionException(super.message, {super.code});
}
