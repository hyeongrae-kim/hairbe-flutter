import 'package:hairbe_front/common/exception/base_exception.dart';

class CustomServerException extends BaseException {
  CustomServerException(String message) : super('서버 오류', message);
}