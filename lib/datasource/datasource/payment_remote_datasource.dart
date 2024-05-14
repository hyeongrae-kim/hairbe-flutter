import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/exception/custom_payment_exception.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

final paymentRemoteDataSourceProvider = Provider<PaymentRemoteDatasource>((ref) {
  final paymentRemoteDataSource = PaymentRemoteDatasource._();
  return paymentRemoteDataSource;
});

class PaymentRemoteDatasource {

  PaymentRemoteDatasource._();

  Future<void> purchaseAiHairShop() async {
    try {
      Offerings offerings = await Purchases.getOfferings();
      Package package;

      if (offerings.current != null && offerings.current!.availablePackages.isNotEmpty) {
        final packages = offerings.current!.availablePackages.where((element) => element.identifier == 'coins-1500').toList();
        if (packages.length != 1) {
          throw CustomPaymentException("상품 정보를 잘못 가져왔습니다.");
        } else {
          package = packages[0];
        }
      } else {
        throw CustomPaymentException("상품 정보가 비었습니다.");
      }
      await Purchases.purchasePackage(package).catchError((e) {
        final errorCode = PurchasesErrorHelper.getErrorCode(e);
        if (errorCode != PurchasesErrorCode.purchaseCancelledError) {
          throw CustomPaymentException(e.toString());
        } else {
          throw CustomPaymentException(CustomPaymentException.rejectFromUser);
        }
      });
    } on PlatformException catch (e) {
      throw CustomPaymentException("결제에 실패하였습니다.");
    }
  }

  Future<String> getUserPaymentId() async => await Purchases.appUserID;

  Future<void> setUserNameToPayment(String userName) async {
    await Purchases.setAttributes({"user_name": userName});
  }
}