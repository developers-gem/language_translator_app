import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../service/api_service.dart';

class ForgotPasswordController extends GetxController {
  // Text Controller
  final emailController = TextEditingController();
  final ApiService _apiService = ApiService();
  //Observable states for UI updates
  var isLoading = false.obs;
  var emailError = "".obs;

  /// Validation Logic
  bool validate() {
    emailError.value = "";
    
    if (emailController.text.isEmpty) {
      emailError.value = "Email is required";
      return false;
    } else if (!GetUtils.isEmail(emailController.text)) {
      emailError.value = "Enter a valid email address";
      return false;
    }
    return true;
  }

  /// API Integration
  Future<void> sendResetLink() async {
    if (!validate()) return;

    try {
      isLoading.value = true;

      final response = await _apiService.resetPassword(emailController.text.toString().trim());
      //await Future.delayed(const Duration(seconds: 1));
      if (response.statusCode == 200) {
        print("forgot password ${response}");
        Get.snackbar(
          "Success",
          "Password reset link sent to your email",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
          margin: const EdgeInsets.all(15),
        );
      }
      else{

        emailError.value = "User not found with this email";
        print("else forgot password ${response}");
      }

    // Simulating API delay

      // bool isSuccess = true; // Replace with actual response check: response.statusCode == 200


    } catch (e) {
      Get.snackbar(
        "Error",
        "Something went wrong. Please try again.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
        margin: const EdgeInsets.all(15),
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}