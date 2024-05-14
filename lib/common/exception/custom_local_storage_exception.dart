import 'package:hairbe_front/common/exception/base_exception.dart';

class CustomLocalStorageException extends BaseException {
  CustomLocalStorageException(String message) : super('로컬 저장소 오류', message);
}