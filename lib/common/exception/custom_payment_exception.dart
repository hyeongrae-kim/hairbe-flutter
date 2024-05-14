import 'package:hairbe_front/common/exception/base_exception.dart';

class CustomPaymentException extends BaseException {

  CustomPaymentException(String message) : super('결제 오류', message);

  static String get rejectFromUser => "사용자 구매 거절";
}