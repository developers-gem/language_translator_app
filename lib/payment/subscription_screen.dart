import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:language_translator_app/payment/subscription_controller.dart';

import '../service/storage_service.dart';
class SubscriptionScreen extends StatefulWidget {

  const SubscriptionScreen({Key? key}) : super(key: key);

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();

}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> _subscription;
  List<ProductDetails> _products = [];
  bool _isLoading = true;
  bool _useDummyProducts = false;

  SubscriptionController _subscriptionController=Get.put(SubscriptionController());
  final StorageService _storage = Get.find<StorageService>();

  final Set<String> _productIds = {
    'com.mothertonguetranslator.ios.monthly',
    'com.mothertonguetranslator.ios.yearly',
  };

  @override
  void initState() {
    super.initState();
    if(Platform.isIOS) {
      final Stream<List<PurchaseDetails>> purchaseUpdated = _inAppPurchase.purchaseStream;
      _subscription = purchaseUpdated.listen((purchaseDetailsList) {
        _listenToPurchaseUpdated(purchaseDetailsList);
      }, onDone: () {
        _subscription.cancel();
      }, onError: (error) {
        print('Purchase error: $error');
      });
      _loadProducts();
    }
  }
  @override
  void dispose() {
    if(Platform.isIOS) {
      _subscription.cancel();
    }
    super.dispose();
  }

  Future<void> _loadProducts() async {
    final bool available = await _inAppPurchase.isAvailable();
    if(!available) {
      setState(() {
        _useDummyProducts = true;
        _isLoading = false;
      });
      return;
    }
    final ProductDetailsResponse response = await _inAppPurchase.queryProductDetails(_productIds);
    if(response.notFoundIDs.isNotEmpty) {
      debugPrint("Products not found: ${response.notFoundIDs}");
      setState(() {
        _useDummyProducts = true;
        _isLoading = false;
      });
      return;
    }
    if (response.productDetails.isEmpty) {
      setState(() {
        _useDummyProducts = true;
        _isLoading = false;
      });
      return;
    }
    setState(() {
      _products = response.productDetails;
      _useDummyProducts = false;
      _isLoading = false;
    });
  }

  void _buySubscription(ProductDetails productDetails) {
    PurchaseParam purchaseParam = PurchaseParam(productDetails: productDetails);
    _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
  }
  Future<void> _listenToPurchaseUpdated(List<PurchaseDetails> purchaseDetailsList) async {
    for (PurchaseDetails purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        _showToast("Purchase pending...");
      } else if(purchaseDetails.status == PurchaseStatus.error) {
        _showToast("Error: ${purchaseDetails.error?.message}");
      } else if(purchaseDetails.status == PurchaseStatus.purchased ||
          purchaseDetails.status == PurchaseStatus.restored) {
          _showToast("Purchase successful!");
          /// upload this data to server
        String receiptData = purchaseDetails.verificationData.serverVerificationData;
        print("receiptData ${receiptData}");

        // final isVerified = await _verifyReceiptOnBackend(receiptData);
        //   if(isVerified) {
        //     _unlockPremiumFeatures();
        //     if(purchaseDetails.pendingCompletePurchase) {
        //       await _inAppPurchase.completePurchase(purchaseDetails);
        //     }
        //   } else {
        //     _showToast("Payment verification failed");
        //   }
         if(purchaseDetails.pendingCompletePurchase) {
           _inAppPurchase.completePurchase(purchaseDetails);
         }
      }
    }
  }


  Future<bool> _verifyReceiptOnBackend(String receiptData) async {
    try {
      final success =
      await _subscriptionController.verifyPayment(receiptData);

      return success;
    } catch (e) {
      debugPrint("Verification error: $e");
      return false;
    }
  }

  // Future<bool> _verifyReceiptOnBackend(String receiptData) async {
  //    //Implement your backend verification here
  //    final success = await _subscriptionController.verifyPayment(receiptData);
  //    setState(() => _isLoading = false);
  //    if(success) {
  //      if(mounted) {
  //        ScaffoldMessenger.of(context).showSnackBar(
  //          const SnackBar(
  //            content: Text('payment scheduled successfully!'),
  //            backgroundColor: Colors.green,
  //          ),
  //        );
  //         // Navigator.pop(context,true);
  //      }
  //    }
  //    return true;
  // }
  void _unlockPremiumFeatures() {
    _showToast("Premium features unlocked successfully!");
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar:AppBar(
        title:const Text(
          'Upgrade to Premium',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor:Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon:Icon(
            Theme.of(context).platform == TargetPlatform.iOS
                ? Icons.arrow_back_ios
                : Icons.arrow_back,
                  color: Colors.black,
          ),
          onPressed: () {
            if(Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body:_isLoading
          ? const Center(child: CircularProgressIndicator())
          : _useDummyProducts
              ? _buildDummyProductList()
              :Platform.isIOS?_buildRealProductList():_buildDummyProductList(),
    );
  }

  Widget _buildRealProductList() {
    if (_products.isEmpty) {
      return Center(
          child: Container(
        child: Text("Product not found!"),
      ));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final product = _products[index];
        final isYearly = product.id.toLowerCase().contains('yearly');

        return _buildProductCard(
          title: product.title,
          price: product.price,
          description: product.description,
          isYearly: isYearly,
          onPressed: () => _buySubscription(product),
        );
      },
    );
  }

  Widget _buildDummyProductList() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 60,
            color: Colors.grey,
          ),
          SizedBox(height: 12),
          Text(
            'Products not found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'No subscription plans are available.',
            style: TextStyle(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildProductCard({
    required String title,
    required String price,
    required String description,
    required bool isYearly,
    required VoidCallback onPressed,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      price,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A8A),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Subscribe Now',
                      style: TextStyle(fontSize: 16, color: Color(0xffFFFFFF)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumCard({
    required String title,
    required String price,
    required String description,
    required String pricePerMonth,
    required String period,
    required bool isPopular,
    required List<String> features,
    required VoidCallback onPressed,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isPopular)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: const BoxDecoration(
                color: Color(0xFF1E3A8A),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: const Text(
                '🔥 MOST POPULAR',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          price,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                        if (period != 'lifetime')
                          Text(
                            '$pricePerMonth / month',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[500],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 16),
                ...features.map((feature) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            size: 20,
                            color: Color(0xFF10B981),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              feature,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A8A),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      period == 'lifetime' ? 'Buy Lifetime' : 'Subscribe Now',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

