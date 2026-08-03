/// Base application exception to bubble domain-friendly messages
class AppException implements Exception {
  final String code;
  final String message;
  final StackTrace? stackTrace;

  const AppException(
      {required this.code, required this.message, this.stackTrace});

  @override
  String toString() => message;
}
