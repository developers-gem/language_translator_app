// // lib/services/payment/payment_service.dart
//
// abstract class PaymentService {
//   Future<bool> initialize();
//   Future<bool> purchaseSubscription();
//   Future<bool> restorePurchases();
//   Future<bool> hasActiveSubscription();
// }

// final PaymentService paymentService = Get.find<PaymentService>();
// void checkPremiumAccess() async {
//   bool isPremium = await paymentService.hasActiveSubscription();
//
//   if (!isPremium) {
//     // The subscription has ended or was never purchased.
//     // Show paywall or lock premium features.
//     Get.to(() => const PremiumPaywallScreen());
//   } else {
//     // Subscription is active. Allow access.
//   }
// }