// // lib/services/payment/payment_service.dart (add factory at bottom)
// import 'dart:io';
// import 'stripe_payment_service.dart';
// import 'iap_payment_service.dart';
//
// class PaymentFactory {
//   static PaymentService create() {
//     if (Platform.isIOS) {
//       print("🍎 Using Apple IAP");
//       return IAPPaymentService();
//     } else if (Platform.isAndroid) {
//       print("🤖 Using Stripe");
//       return StripePaymentService();
//     } else {
//       throw UnsupportedError("Platform not supported for payments");
//     }
//   }
// }