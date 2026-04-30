import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../service/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../service/storage_service.dart';

class LoginController extends GetxController {
  final ApiService _apiService = ApiService();

  // Text Controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final StorageService _storage = StorageService();
  // Observables
  var isLoading = false.obs;
  var emailError = "".obs;
  var passwordError = "".obs;

  // Validation Logic
  bool _isValid() {
    bool valid = true;

    // Email Validation
    if (emailController.text.trim().isEmpty) {
      emailError.value = "Email is required";
      valid = false;
    } else if (!GetUtils.isEmail(emailController.text.trim())) {
      emailError.value = "Enter a valid email address";
      valid = false;
    } else {
      emailError.value = "";
    }

    // Password Validation
    if (passwordController.text.trim().isEmpty) {
      passwordError.value = "Password is required";
      valid = false;
    } else if (passwordController.text.length < 6) {
      passwordError.value = "Password must be at least 6 characters";
      valid = false;
    } else {
      passwordError.value = "";
    }

    return valid;
  }

  // Submit Logic
  Future<void> validateAndSubmit() async {
    if (_isValid()) {
      try {
        isLoading.value = true;

        final response = await _apiService.login(
          emailController.text.trim(),
          passwordController.text.trim(),
        );

        if (response.statusCode == 200) {

          print("Login Data ${response}");
          // Success: Save token and navigate
          // e.g. SharedPreferences.save(response.data['token']);
          await _storage.saveLoginStatus(true,token:response.data['token']);
          Get.snackbar("Success", "Login successful",
              backgroundColor: Colors.green, colorText: Colors.white);
          Get.offAllNamed('/home'); // Your Home Route
        }
      } catch (e) {
        Get.snackbar("Error", e.toString(),
            backgroundColor: Colors.red, colorText: Colors.white);
      } finally {
        isLoading.value = false;
      }
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
// class LoginController extends GetxController {
//   final ApiService _apiService = ApiService();
//
//   // Text Controllers
//   final emailController = TextEditingController();
//   final passwordController = TextEditingController();
//
//   // Observables for Loading and Errors
//   var isLoading = false.obs;
//   var emailError = "".obs;
//   var passwordError = "".obs;
//
//   // Validation Logic
//   bool _isValid() {
//     bool valid = true;
//
//     if (emailController.text.isEmpty) {
//       emailError.value = "Email is required";
//       valid = false;
//     } else if (!GetUtils.isEmail(emailController.text)) {
//       emailError.value = "Enter a valid email";
//       valid = false;
//     } else {
//       emailError.value = "";
//     }
//
//     if (passwordController.text.isEmpty) {
//       passwordError.value = "Password is required";
//       valid = false;
//     } else if (passwordController.text.length < 6) {
//       passwordError.value = "Password must be at least 6 characters";
//       valid = false;
//     } else {
//       passwordError.value = "";
//     }
//
//     return valid;
//   }
//
//   // API Call logic
//   Future<void> login() async {
//     if (!_isValid()) return;
//
//     try {
//       isLoading.value = true;
//
//       final response = await _apiService.login(
//         emailController.text.trim(),
//         passwordController.text.trim(),
//       );
//
//       if (response.statusCode == 200) {
//         // Handle Success (e.g., save token, navigate to home)
//         String token = response.data['token'];
//         // Example: StorageService.to.saveToken(token);
//
//         Get.snackbar("Success", "Login Successful",
//             backgroundColor: Colors.green, colorText: Colors.white);
//
//         Get.offAllNamed('/bottomNav'); // Navigate to main screen
//       }
//     } catch (e) {
//       Get.snackbar("Login Failed", e.toString(),
//           backgroundColor: Colors.red, colorText: Colors.white);
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   @override
//   void onClose() {
//     emailController.dispose();
//     passwordController.dispose();
//     super.onClose();
//   }
// }