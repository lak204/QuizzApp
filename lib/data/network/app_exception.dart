class AppException implements Exception {
  final String message;
  final String? prefix;
  final dynamic error;

  AppException({
    required this.message,
    this.prefix,
    this.error,
  });

  @override
  String toString() {
    return '${prefix ?? 'Error'}: $message';
  }
}

class NetworkException extends AppException {
  NetworkException({required super.message, super.error})
      : super(prefix: 'Network Error');
}

class BadRequestException extends AppException {
  BadRequestException({required super.message, super.error})
      : super(prefix: 'Bad Request');
}

class UnauthorizedException extends AppException {
  UnauthorizedException({required super.message, super.error})
      : super(prefix: 'Unauthorized');
}

class NotFoundException extends AppException {
  NotFoundException({required super.message, super.error})
      : super(prefix: 'Not Found');
}

class ServerException extends AppException {
  ServerException({required super.message, super.error})
      : super(prefix: 'Server Error');
}

class TimeoutException extends AppException {
  TimeoutException({required super.message, super.error})
      : super(prefix: 'Timeout');
}
