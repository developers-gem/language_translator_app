// import 'package:flutter/material.dart';
// import 'dart:async';
// import 'package:in_app_purchase/in_app_purchase.dart';
//
// class PremiumScreen extends StatefulWidget {
//   @override
//   _PremiumScreenState createState() => _PremiumScreenState();
// }
//
// class _PremiumScreenState extends State<PremiumScreen> {
//   final InAppPurchase _iap = InAppPurchase.instance;
//   late StreamSubscription<List<PurchaseDetails>> _subscription;
//
//   List<ProductDetails> _products = [];
//   bool _isAvailable = false;
//   bool _loading = true;
//
//   // 1. Define your IDs (Must match Play Store / App Store exactly)
//   static const Set<String> _kIds = {
//     'premium_weekly',
//     'premium_monthly',
//     'premium_yearly',
//   };
//
//   @override
//   void initState() {
//     super.initState();
//
//     // 2. Listen to the purchase stream (MANDATORY)
//     final Stream<List<PurchaseDetails>> purchaseUpdated = _iap.purchaseStream;
//     _subscription = purchaseUpdated.listen((purchaseDetailsList) {
//       _listenToPurchaseUpdated(purchaseDetailsList);
//     }, onDone: () {
//       _subscription.cancel();
//     }, onError: (error) {
//       // Handle error here
//     });
//
//     _initialize();
//   }
//
//   @override
//   void dispose() {
//     _subscription.cancel(); // Always cancel the stream
//     super.dispose();
//   }
//
//   Future<void> _initialize() async {
//     _isAvailable = await _iap.isAvailable();
//     if (_isAvailable) {
//       final ProductDetailsResponse response = await _iap.queryProductDetails(_kIds);
//
//       if (response.error == null) {
//         setState(() {
//           _products = response.productDetails;
//           _loading = false;
//         });
//       }
//     }
//   }
//
//   // 3. Handle the purchase outcome
//   void _listenToPurchaseUpdated(List<PurchaseDetails> purchaseDetailsList) {
//     purchaseDetailsList.forEach((PurchaseDetails purchaseDetails) async {
//       if (purchaseDetails.status == PurchaseStatus.pending) {
//         // Show loading indicator
//       } else {
//         if (purchaseDetails.status == PurchaseStatus.error) {
//           // Show error message
//         } else if (purchaseDetails.status == PurchaseStatus.purchased ||
//             purchaseDetails.status == PurchaseStatus.restored) {
//
//           // IMPORTANT: Deliver the content here (e.g., update user status on your server)
//           bool deliverSuccess = await _verifyPurchase(purchaseDetails);
//
//           if (deliverSuccess) {
//             // 4. Mark the transaction as complete
//             if (purchaseDetails.pendingCompletePurchase) {
//               await _iap.completePurchase(purchaseDetails);
//             }
//             ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Purchase Successful!")));
//           }
//         }
//       }
//     });
//   }
//
//   Future<bool> _verifyPurchase(PurchaseDetails purchase) async {
//     // This is where you would call your backend API to verify the receipt
//     // For local testing, just return true
//     return true;
//   }
//
//   void _buyProduct(ProductDetails product) {
//     final PurchaseParam purchaseParam = PurchaseParam(productDetails: product);
//
//     // Subscriptions use 'buyNonConsumable'
//     _iap.buyNonConsumable(purchaseParam: purchaseParam);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Upgrade to Premium")),
//       body: _loading
//           ? Center(child: CircularProgressIndicator())
//           : Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(20.0),
//             child: Text("Choose a plan", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
//           ),
//           Expanded(
//             child: ListView.builder(
//               itemCount: _products.length,
//               itemBuilder: (context, index) {
//                 final product = _products[index];
//                 return Card(
//                   margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                   child: ListTile(
//                     title: Text(product.title),
//                     subtitle: Text(product.price),
//                     trailing: ElevatedButton(
//                       onPressed: () => _buyProduct(product),
//                       child: Text("Subscribe"),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//           TextButton(
//             onPressed: () => _iap.restorePurchases(),
//             child: Text("Restore Purchases"),
//           ),
//           SizedBox(height: 20),
//         ],
//       ),
//     );
//   }
// }
//
//
// // class PremiumScreen extends StatelessWidget {
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: Colors.blueAccent,
// //       body: Padding(
// //         padding: const EdgeInsets.all(30.0),
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Icon(Icons.auto_awesome, color: Colors.white, size: 100),
// //             SizedBox(height: 20),
// //             Text("Go Pro", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
// //             Text("Unlock Offline Mode & Unlimited Camera Scans", style: TextStyle(color: Colors.white70), textAlign: TextAlign.center),
// //             SizedBox(height: 50),
// //             _buildOption("Weekly", "\$4.99"),
// //             _buildOption("Monthly", "\$12.99"),
// //             _buildOption("Yearly", "\$49.99"),
// //             Spacer(),
// //             ElevatedButton(
// //               onPressed: () {},
// //               style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 60)),
// //               child: Text("START FREE TRIAL"),
// //             )
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildOption(String title, String price) {
// //     return Card(
// //       child: ListTile(
// //         title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
// //         trailing: Text(price),
// //       ),
// //     );
// //   }
// // }
//
//
// // import 'package:flutter/material.dart';
// // import 'package:purchases_flutter/purchases_flutter.dart';
// //
// // class PremiumScreen extends StatefulWidget {
// //   @override
// //   _PremiumScreenState createState() => _PremiumScreenState();
// // }
// //
// // class _PremiumScreenState extends State<PremiumScreen> {
// //   List<Package> _availablePackages = [];
// //   bool _isLoading = true;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadOfferings();
// //   }
// //
// //   // 1. Fetch products (Weekly, Monthly, Yearly) from Google/Apple Stores
// //   Future<void> _loadOfferings() async {
// //     try {
// //       Offerings offerings = await Purchases.getOfferings();
// //       if (offerings.current != null && offerings.current!.availablePackages.isNotEmpty) {
// //         setState(() {
// //           _availablePackages = offerings.current!.availablePackages;
// //           _isLoading = false;
// //         });
// //       }
// //     } catch (e) {
// //       setState(() => _isLoading = false);
// //       print("Error loading offerings: $e");
// //     }
// //   }
// //
// //   // 2. Logic to process payment
// //   Future<void> _buyPackage(Package package) async {
// //     try {
// //       CustomerInfo customerInfo = (await Purchases.purchasePackage(package)) as CustomerInfo;
// //
// //       // Check if "premium" entitlement is active after purchase
// //       if (customerInfo.entitlements.all["premium"]?.isActive ?? false) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(content: Text("Purchase Successful! You are now Pro.")),
// //         );
// //         Navigator.pop(context, true); // Return to camera screen
// //       }
// //     } catch (e) {
// //       print("Purchase failed: $e");
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: Colors.blueAccent,
// //       body: _isLoading
// //           ? Center(child: CircularProgressIndicator(color: Colors.white))
// //           : Padding(
// //         padding: const EdgeInsets.all(30.0),
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Icon(Icons.auto_awesome, color: Colors.white, size: 80),
// //             SizedBox(height: 10),
// //             Text("Go Pro", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
// //             Text("Unlock Unlimited Camera Scans", style: TextStyle(color: Colors.white70), textAlign: TextAlign.center),
// //             SizedBox(height: 30),
// //
// //
// //             Expanded(
// //               child: ListView.builder(
// //                 itemCount: _availablePackages.length,
// //
// //                 itemBuilder: (context, index) {
// //                   final package = _availablePackages[index];
// //                   return Card(
// //                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
// //                     margin: EdgeInsets.only(bottom: 15),
// //                     child: ListTile(
// //                       contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
// //                       title: Text(
// //                           package.storeProduct.title,
// //                           style: TextStyle(fontWeight: FontWeight.bold)
// //                       ),
// //                       subtitle: Text(package.storeProduct.description),
// //                       trailing: Text(
// //                         // package.storeProduct.priceString,
// //                         package.storeProduct.priceString,
// //                         style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 16),
// //                       ),
// //                       onTap: () => _buyPackage(package),
// //                     ),
// //                   );
// //                 },
// //               ),
// //             ),
// //
// //             TextButton(
// //               onPressed: () => Navigator.pop(context),
// //               child: Text("NOT NOW", style: TextStyle(color: Colors.white70)),
// //             )
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
