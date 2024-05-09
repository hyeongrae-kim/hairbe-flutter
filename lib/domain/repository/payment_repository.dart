abstract interface class PaymentRepository {
  Future<void> purchaseAiHairShop();
  Future<String> getUserPaymentId();
  Future<void> setUserName(String userName);
}