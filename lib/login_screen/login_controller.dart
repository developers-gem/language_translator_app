import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../service/api_service.dart';
import '../service/storage_service.dart';

class LoginController extends GetxController {
  final ApiService _apiService = ApiService();

  // Text Controllers
  late TextEditingController emailController;
  late TextEditingController passwordController;
  // final StorageService _storage = StorageService();

  final StorageService _storage = Get.find<StorageService>();
  // Observables
  var isLoading = false.obs;
  var emailError = "".obs;
  var passwordError = "".obs;
  var isPasswordVisible = false.obs;

  @override
  void onInit() {
    super.onInit();
    initializeControllers();
  }

  // Initialize TextEditingControllers
  void initializeControllers() {
    emailController = TextEditingController();
    passwordController = TextEditingController();
  }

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
          Get.offAllNamed('/home');
        }
        else{

          final errorMsg = response.data is Map
              ? (response.data['msg'] ?? 'Login failed')
              : response.data.toString();
          Get.snackbar("Error", errorMsg,
              backgroundColor: Colors.red, colorText: Colors.white);
        }
      } catch (e) {
        print("Error ${e.toString()}");

        Get.snackbar("Error", e.toString(),
            backgroundColor: Colors.red, colorText: Colors.white);
      } finally {
        isLoading.value = false;
      }
    }
  }



  @override
  void onClose() {
    // Don't dispose here - let the widget handle it
    super.onClose();
  }

  // Manual disposal method to be called when needed
  void disposeControllers() {
    emailController.dispose();
    passwordController.dispose();
  }
}
