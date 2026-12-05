import 'package:hairbe_front/datasource/datasource/payment_remote_datasource.dart';
import 'package:hairbe_front/domain/repository/payment_repository.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  final PaymentRemoteDatasource _paymentRemoteDataSource;

  PaymentRepositoryImpl(this._paymentRemoteDataSource);

  @override
  Future<void> purchaseAiHairShop() async {
    await _paymentRemoteDataSource.purchaseAiHairShop();
  }

  @override
  Future<String> getUserPaymentId() async {
    return await _paymentRemoteDataSource.getUserPaymentId();
  }

  @override
  Future<void> setUserName(String userName) async {
    await _paymentRemoteDataSource.setUserNameToPayment(userName);
  }
}