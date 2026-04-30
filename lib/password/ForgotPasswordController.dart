import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgotPasswordController extends GetxController {
  // Text Controller
  final emailController = TextEditingController();

  // Observable states for UI updates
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

      // --- REPLACE WITH YOUR ACTUAL API CALL ---
      // Example using a hypothetical ApiService or GetConnect:
      /*
      var response = await _apiProvider.post(
        '/auth/forgot-password', 
        {'email': emailController.text.trim()}
      );
      */

      // Simulating API delay
      await Future.delayed(const Duration(seconds: 2));
      bool isSuccess = true; // Replace with actual response check: response.statusCode == 200

      if (isSuccess) {
        Get.snackbar(
          "Success",
          "Password reset link sent to your email",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
          margin: const EdgeInsets.all(15),
        );
        
        // Optionally navigate back or to an OTP screen
        // Get.toNamed(AppRoutes.otpVerification);
      } else {
        emailError.value = "User not found with this email";
      }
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