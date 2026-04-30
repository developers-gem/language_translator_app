import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PasswordController extends GetxController {
  // controllers
  final emailController = TextEditingController();
  final otpController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  //states
  final isLoading = false.obs;
  final isPasswordVisible = false.obs;

  /// STEP 1: Send OTP
  Future<void> sendOtp() async {
    if(!GetUtils.isEmail(emailController.text)) {
      Get.snackbar("Invalid", "Please enter valid email");
      return;
    }

    isLoading.value = true;

    Map<String, dynamic> data = {
      "email": emailController.text.trim(),
    };

    //  🔴API CALL HERE
    //   ApiService.client.post(verifygenerateOtp,data: data).then((value) {
    //     isLoading.value = false;
    //     Get.to(() => const ForgotPasswordOtpView());
    //   }).onError((error, stackTrace) {
    //     isLoading.value = false;
    //   });
    // }

    // STEP 2: Verify OTP
    Future<void> verifingOtp() async {
      if (otpController.text.length != 4) {
        Get.snackbar("Invalid OTP", "Enter 6 digit OTP");
        return;
      }

      isLoading.value = true;
      Map<String, dynamic> data = {
        "email": emailController.text.trim(),
        "otp": otpController.text.trim()
      };

      // 🔴 API CALL HERE
      // ApiService.client.post(verifyOtp,data: data).then((value) {
      //   isLoading.value = false;
      //   Get.to(() => const ForgotPasswordResetView());
      // }).onError((error, stackTrace) {
      //   isLoading.value = false;
      // });

    }

    /// STEP 3: Reset Password
    Future<void> resetPassword() async {
      if(passwordController.text.length < 6) {
        Get.snackbar("Weak Password", "Minimum 6 characters required");
        return;
      }

      if (passwordController.text != confirmPasswordController.text) {
        Get.snackbar("Mismatch", "Passwords do not match");
        return;
      }

      isLoading.value = true;
      Map<String, dynamic> data = {
        "email": emailController.text.trim(),
        "new_password": passwordController.text.trim(),
        "confirm_password": confirmPasswordController.text.trim()
      };

      // 🔴 API CALL HERE
      // ApiService.client.post(updatePassword,data: data).then((value) {
      //   isLoading.value = false;
      //   Get.snackbar("Success", "Password changed successfully");
      //   Get.offAllNamed(AppRoutes.login);
      // }).onError((error, stackTrace) {
      //   isLoading.value = false;
      //   String msg = NetworkExceptions.handleError(error,StackTrace.current);
      //   Fluttertoast.showToast(msg: msg);
      // });


    }

    @override
    void onClose() {
      emailController.dispose();
      otpController.dispose();
      passwordController.dispose();
      confirmPasswordController.dispose();
      super.onClose();
    }

  }
}
