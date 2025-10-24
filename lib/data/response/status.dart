/// Enum representing the status of API responses
enum Status {
  /// Request is loading
  loading,
  
  /// Request completed successfully
  success,
  
  /// Request failed with an error
  error,
  
  /// Request was cancelled
  cancelled,
  
  /// No data available
  empty,
}
