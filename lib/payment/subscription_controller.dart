
// // lib/controllers/subscription_controller.dart
// import 'package:get/get.dart';
// import 'dart:io';
// import '../services/payment/payment_service.dart';
// import '../services/payment/stripe_payment_service.dart';
// import '../services/payment/iap_payment_service.dart';
import 'dart:convert';
import 'dart:ffi';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:language_translator_app/app_routes.dart';

import '../service/api_service.dart';
import '../service/storage_service.dart';

class SubscriptionController extends GetxController {
// late final PaymentService _paymentService;
     final RxBool isLoading = false.obs;
  late RxBool isPremium = false.obs;
  final RxString errorMessage = ''.obs;
  final ApiService _apiService = ApiService();
  final StorageService _storageService = Get.find<StorageService>();
  @override
  void onInit() async {
    super.onInit();
     // ✅ Auto-select correct payment gateway
     // _paymentService = PaymentFactory.create();
     // await _paymentService.initialize();
  }
//   Future<void> subscribe() async {
//     isLoading.value = true;
//     try {
//       final success = await _paymentService.purchaseSubscription();
//       if (success) {
//         isPremium.value = true;
//       } else {
//         errorMessage.value = "Purchase failed. Try again.";
//       }
//     } catch (e) {
//       errorMessage.value = e.toString();
//     }
//     isLoading.value = false;
//   }
//   Future<void> restore() async {
//     isLoading.value = true;
//     await _paymentService.restorePurchases();
//     isLoading.value = false;
//   }

  Future<Response?> syncSubscriptionWithBackend() async {
    try {
      Dio dio = Dio();
      String? token = await _storageService.getAuthToken();
      print("token  ${token}");
      Response response = await dio.get(
        "https://language-backend-f9qf.onrender.com/api/subscriptions/my-plan",
        options: Options(
          headers: {
            "Accept": "application/json",
            "Authorization": "Bearer $token",
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        print("data  ${data}");

        bool active = data["isPremium"] ?? false;
        isPremium.value = active;
        await _storageService.saveUserPremiumStatus(
          true,
          data["isPremium"] ?? "",
        );
      }
      return response;
    } catch (e) {
      debugPrint("Failed to sync subscription status: $e");
      return null;
    }
  }

  Future<bool> verifyPayment(String? receiptData) async {
    try {
      isLoading.value = true;
      // final Map<String, dynamic> data = {
      //  "receiptData": receiptData,
      // };
      print("SENDING DATA: $receiptData");
      //final response = await _apiService.verifySubscription(data);
      Dio dio = Dio();
      FormData formData = FormData.fromMap({
        "receiptData": receiptData,
      });
      String? token = await _storageService.getAuthToken();
      print("token: $token");
      Response response = await dio.post(
        "https://language-backend-f9qf.onrender.com/api/subscriptions/verify",
        data: formData,
        options: Options(
          headers: {
            "Content-Type":"multipart/form-data",
            "Accept": "application/json",
            "Authorization":"Bearer $token",
          },
        ),
      );
      if(response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar("Success", "payment verified successfully!",
            backgroundColor: Colors.green, colorText: Colors.white);
        Get.offAllNamed(AppRoutes.home);
        return true;
      } else {
        print("message ${response.data['msg']}");
        // final errorMsg = response.data is Map
        //     ? (response.data['msg'] ?? 'verification failed')
        //     : response.data.toString();
        // Get.snackbar("Error", errorMsg,
        //     backgroundColor: Colors.red, colorText: Colors.white);
        return false;
      }
    }
    catch (e) {
      Get.snackbar("Error", e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}