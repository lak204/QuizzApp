import 'status.dart';

/// Generic wrapper class for API responses
class ApiResponse<T> {
  /// Response status
  final Status status;
  
  /// Response data
  final T? data;
  
  /// Error message if any
  final String? message;
  
  /// Error code if any
  final int? errorCode;

  const ApiResponse({
    required this.status,
    this.data,
    this.message,
    this.errorCode,
  });

  /// Create a loading response
  factory ApiResponse.loading() {
    return const ApiResponse(status: Status.loading);
  }

  /// Create a success response
  factory ApiResponse.success(T data) {
    return ApiResponse(
      status: Status.success,
      data: data,
    );
  }

  /// Create an error response
  factory ApiResponse.error(String message, {int? errorCode}) {
    return ApiResponse(
      status: Status.error,
      message: message,
      errorCode: errorCode,
    );
  }

  /// Create an empty response
  factory ApiResponse.empty() {
    return const ApiResponse(status: Status.empty);
  }

  /// Check if response is loading
  bool get isLoading => status == Status.loading;

  /// Check if response is successful
  bool get isSuccess => status == Status.success;

  /// Check if response has error
  bool get isError => status == Status.error;

  /// Check if response is empty
  bool get isEmpty => status == Status.empty;

  @override
  String toString() {
    return 'ApiResponse(status: $status, data: $data, message: $message, errorCode: $errorCode)';
  }
}
