class AppResult<T> {
  const AppResult._({this.data, this.errorMessage});

  const AppResult.success(T data) : this._(data: data);

  const AppResult.failure(String errorMessage)
    : this._(errorMessage: errorMessage);

  final T? data;
  final String? errorMessage;

  bool get isSuccess => errorMessage == null;

  T get requireData {
    if (!isSuccess || data == null) {
      throw StateError('Result does not contain data.');
    }
    return data as T;
  }
}
