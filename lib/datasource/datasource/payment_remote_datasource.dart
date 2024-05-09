import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

final paymentRemoteDataSourceProvider = Provider<PaymentRemoteDatasource>((ref) {
  final paymentRemoteDataSource = PaymentRemoteDatasource._();
  return paymentRemoteDataSource;
});

class PaymentException implements Exception {
  final String message;
  final StackTrace? stackTrace;

  PaymentException(this.message) : stackTrace = StackTrace.current;

  static String get rejectFromUser => "사용자 구매 거절";

  @override
  String toString() => "PaymentException: $message";
}

class PaymentRemoteDatasource {

  PaymentRemoteDatasource._();

  Future<void> purchaseAiHairShop() async {
    try {
      Offerings offerings = await Purchases.getOfferings();
      Package package;

      if (offerings.current != null && offerings.current!.availablePackages.isNotEmpty) {
        final packages = offerings.current!.availablePackages.where((element) => element.identifier == 'coins-1500').toList();
        if (packages.length != 1) {
          throw PaymentException("패키지 정보를 잘못 가져왔습니다.");
        } else {
          package = packages[0];
        }
      } else {
        throw PaymentException("패키지 정보가 비었습니다.");
      }
      await Purchases.purchasePackage(package).catchError((e) {
        final errorCode = PurchasesErrorHelper.getErrorCode(e);
        if (errorCode != PurchasesErrorCode.purchaseCancelledError) {
          throw PaymentException(e.toString());
        } else {
          throw PaymentException(PaymentException.rejectFromUser);
        }
      });
    } on PlatformException catch (e) {
      throw PaymentException(e.toString());
    }
  }

  Future<String> getUserPaymentId() async => await Purchases.appUserID;

  Future<void> setUserNameToPayment(String userName) async {
    await Purchases.setAttributes({"user_name": userName});
  }
}