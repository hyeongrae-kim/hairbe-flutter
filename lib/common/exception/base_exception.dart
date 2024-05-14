class BaseException implements Exception {
  final String type;
  final String message;
  final StackTrace? stackTrace;

  BaseException(this.type, this.message) : stackTrace = StackTrace.current;

  static String get userInfoException => '사용자 정보 오류';

  @override
  String toString() {
    return 'BaseException{type: $type, message: $message}';
  }
}