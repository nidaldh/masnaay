/// Generic result wrapper for operations that can succeed or fail
class Result<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  const Result._({
    this.data,
    this.error,
    required this.isSuccess,
  });

  /// Create a successful result
  factory Result.success(T data) {
    return Result._(
      data: data,
      isSuccess: true,
    );
  }

  /// Create a failed result
  factory Result.failure(String error) {
    return Result._(
      error: error,
      isSuccess: false,
    );
  }

  /// Check if the result is a failure
  bool get isFailure => !isSuccess;

  /// Get data or throw if failed
  T get dataOrThrow {
    if (isFailure) {
      throw Exception(error ?? 'Operation failed');
    }
    return data!;
  }

  /// Get data or return default value
  T dataOrDefault(T defaultValue) {
    return isSuccess ? data! : defaultValue;
  }

  /// Transform the data if successful
  Result<R> map<R>(R Function(T data) transform) {
    if (isFailure) {
      return Result.failure(error!);
    }
    try {
      return Result.success(transform(data as T));
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// Chain operations
  Result<R> flatMap<R>(Result<R> Function(T data) transform) {
    if (isFailure) {
      return Result.failure(error!);
    }
    return transform(data as T);
  }

  @override
  String toString() {
    return isSuccess ? 'Success: $data' : 'Failure: $error';
  }
}
