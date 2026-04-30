import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../service/api_service.dart';

class SignUpController extends GetxController {
  final ApiService _apiService = ApiService();

  // Text Controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final dobController = TextEditingController();
  final passwordController = TextEditingController();

  // Observables
  var isLoading = false.obs;
  var selectedGender = "".obs; // "male" or "female"

  // Error Message Observables
  var nameError = "".obs;
  var emailError = "".obs;
  var genderError = "".obs;
  var dobError = "".obs;
  var passwordError = "".obs;

  void selectGender(String val) {
    selectedGender.value = val;
    genderError.value = ""; // Clear error when selected
  }

  // Validation Logic
  bool _isValid() {
    bool valid = true;

    if (nameController.text.trim().isEmpty) {
      nameError.value = "Name is required";
      valid = false;
    } else {
      nameError.value = "";
    }

    if (!GetUtils.isEmail(emailController.text.trim())) {
      emailError.value = "Enter a valid email address";
      valid = false;
    } else {
      emailError.value = "";
    }

    if (passwordController.text.length < 6) {
      passwordError.value = "Password must be at least 6 characters";
      valid = false;
    } else {
      passwordError.value = "";
    }

    // Gender is marked as Optional in UI, but if you want to validate it:
    // if (selectedGender.value.isEmpty) { genderError.value = "Select gender"; valid = false; }

    return valid;
  }

  //API Submission Logic
  Future<void> validateAndSubmit() async {
    if(!_isValid()) return;
    try {
      isLoading.value = true;
      final Map<String, dynamic> signupData = {
        "name": nameController.text.trim(),
        "email": emailController.text.trim(),
        "gender": selectedGender.value,
        "dob": dobController.text.trim(),
        "password": passwordController.text,
      };

      final response = await _apiService.signUp(signupData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar("Success", "Account created successfully!",
            backgroundColor: Colors.green, colorText: Colors.white);
        print("Error response"+ response.data);
        // Navigate to Login or Dashboard
        Get.offAllNamed('/login');
      }
      else{
        print("Error response"+ response.data+ "status code"+ response.statusCode.toString());
      }
    } catch (e) {
      Get.snackbar("Error", e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    dobController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}