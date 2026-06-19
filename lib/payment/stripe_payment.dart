// // lib/services/payment/stripe_payment_service.dart
// import 'package:flutter_stripe/flutter_stripe.dart';
// import 'payment_service.dart';
//
// class StripePaymentService implements PaymentService {
//
//   @override
//   Future<bool> initialize() async {
//     Stripe.publishableKey = "your_stripe_publishable_key";
//     await Stripe.instance.applySettings();
//     return true;
//   }
//   @override
//   Future<bool> purchaseSubscription() async {
//     try {
//       // 1. Call your backend to create PaymentIntent
//       // 2. Present Stripe payment sheet
//       await Stripe.instance.presentPaymentSheet();
//       return true;
//     } catch (e) {
//       print("❌ Stripe error: $e");
//       return false;
//     }
//   }
//
//   @override
//   Future<bool> restorePurchases() async {
//     // Check subscription status from your backend
//     return false;
//   }
//
//   @override
//   Future<bool> hasActiveSubscription() async {
//     // Verify with your backend
//     return false;
//   }
// }