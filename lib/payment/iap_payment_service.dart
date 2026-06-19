// // lib/services/payment/iap_payment_service.dart
// import 'package:in_app_purchase/in_app_purchase.dart';
// import 'payment_service.dart';
//
// class IAPPaymentService implements PaymentService {
//   static const String _productId = 'com.yourapp.premium.monthly';
//   final InAppPurchase _iap = InAppPurchase.instance;
//   List<ProductDetails> _products = [];
//
//   @override
//   Future<bool> initialize() async {
//     final bool available = await _iap.isAvailable();
//     if (!available) return false;
//
//     final response = await _iap.queryProductDetails({_productId});
//     _products = response.productDetails;
//     return true;
//   }
//
//   @override
//   Future<bool> purchaseSubscription() async {
//     if (_products.isEmpty) return false;
//
//     final PurchaseParam param = PurchaseParam(
//       productDetails: _products.first,
//     );
//     return await _iap.buyNonConsumable(purchaseParam: param);
//   }
//
//   @override
//   Future<bool> restorePurchases() async {
//     await _iap.restorePurchases();
//     return true;
//   }
//
//   @override
//   Future<bool> hasActiveSubscription() async {
//     // Check from local storage or receipt validation
//     return false;
//   }
//
// @override
// Future<bool> hasActiveSubscription() async {
//   // 1. Retrieve the list of active purchases from local cache or server receipt
//   List<PurchaseDetails> purchases = await getPastPurchases();
//
//   for (var purchase in purchases) {
//     if (purchase.productID == "your_subscription_id") {
//       // 2. Retrieve the expiration date from the receipt
//       DateTime? expiryDate = getExpirationDateFromReceipt(purchase);
//
//       if (expiryDate != null && expiryDate.isAfter(DateTime.now())) {
//         return true; // Subscription is still active
//       }
//     }
//   }
//   return false; // No active subscriptions found (expired or never purchased)
// }

// }