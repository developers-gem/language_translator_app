import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app_routes.dart';
import '../widget/app_text_field.dart';
import '../widget/translation_button.dart';
import 'signup_controller.dart';

class SignUpView extends GetView<SignUpController> {

  SignUpView({super.key});

  @override
  Widget build(BuildContext context) {
    //const primaryNavy = Color(0xFF2D3A5F);
    const primaryNavy = Color(0xFF1565C0);
    const accentOrange = Color(0xFFC67C4E);
    const softBg = Color(0xFFF8F9FD);
    return Scaffold(
      backgroundColor: softBg,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            /// 1. CURVED HEADER SECTION
            Stack(
              children: [
                Container(
                  height: 280,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: primaryNavy,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(50),
                      bottomRight: Radius.circular(50),
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.white.withOpacity(0.2), width: 2),
                          ),
                          child: CircleAvatar(
                            radius: 45,
                            backgroundColor: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Image.asset('assets/images/mainLogo.png',
                                  fit: BoxFit.contain),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        "Create Account",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        "Join our global community today",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ],
            ),

            /// 2. FLOATING FORM SECTION
            Transform.translate(
              offset: const Offset(0, -30),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    _buildLabel("NAME"),

                    Obx(() => AppTextField(
                      controller: controller.nameController,
                      hint: 'Enter your full name',
                      errorText: controller.nameError.value,
                    )),
                    const SizedBox(height: 20),
                    _buildLabel("EMAIL ADDRESS"),

                    Obx(() => AppTextField(
                      controller: controller.emailController,
                      hint: 'example@mail.com',
                      errorText: controller.emailError.value,
                    )),
                    const SizedBox(height: 20),

                    _buildLabel("GENDER (OPTIONAL)"),
                    const SizedBox(height: 8),

                    Obx(() => Row(
                      children: [
                        _genderOption("Male", "male", Icons.male),
                        const SizedBox(width: 15),
                        _genderOption("Female", "female", Icons.female),
                      ],
                    )),

                    // const SizedBox(height: 20),
                    // _buildLabel("DATE OF BIRTH"),
                    // Obx(() => AppTextField(
                    //   controller: controller.dobController,
                    //   hint: 'YYYY-MM-DD',
                    //   readOnly: true,
                    //   onTap: () => openDatePickerBottomSheet(
                    //       context: context,
                    //       onDateSelected: (date) =>
                    //       controller.dobController.text = date),
                    //   errorText: controller.dobError.value,
                    // )),

                    const SizedBox(height: 20),

                    _buildLabel("PASSWORD"),


                    Obx(() => AppTextField(
                      controller: controller.passwordController,
                      hint: '••••••••',
                      obscure: controller.isPasswordHidden.value,
                      errorText: controller.passwordError.value,
                      suffixIcon: IconButton(
                        icon: Icon(
                          controller.isPasswordHidden.value
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () {
                          controller.isPasswordHidden.value =
                          !controller.isPasswordHidden.value;
                        },
                      ),
                    )),

                    const SizedBox(height: 35),

                    /// PRIMARY BUTTON
                    Obx(() => TranslationButton(
                      isLoading: controller.isLoading.value,
                      title: "SIGN UP NOW",
                      onTap: controller.isLoading.value
                          ? null
                          : controller.validateAndSubmit,
                    )),

                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () {
                            Get.offAllNamed(AppRoutes.home,

                            arguments: {
                              'isPremium': false,
                               // 'userName': 'John Doe',
                               // 'userLanguage': 'Yoruba',
                            },
                          );

                          //   if (Get.arguments != null) {
                          //     isPremium = Get.arguments['isPremium'] ?? false;
                          //     userName = Get.arguments['userName'] ?? "Guest";
                          //   }
                        },
                        child: const Text(
                          "Continue as Guest",
                          style: TextStyle(
                            color: accentOrange,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            /// 3. FOOTER SECTION
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Already have an account? ",
                    style: TextStyle(color: Colors.grey)),
                GestureDetector(
                  onTap: () {

                    if (Get.focusScope?.hasFocus ?? false) {
                      Get.focusScope?.unfocus(); // Closes keyboard and removes focus
                    }

                    // Get.offAllNamed(AppRoutes.login);
                    Get.offNamed(AppRoutes.login);
                  },
                  child: const Text(
                    "Login",
                    style: TextStyle(
                        color: accentOrange, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  /// Label helper for a clean, professional look
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: Colors.grey.shade500,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  /// Modern Segmented Selection for Gender
  Widget _genderOption(String title, String value, IconData icon) {
    bool isSelected = controller.selectedGender.value == value;
    const accentOrange = Color(0xFFC67C4E);
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.selectGender(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? accentOrange.withOpacity(0.1) : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isSelected ? accentOrange : Colors.grey.shade200,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 18, color: isSelected ? accentOrange : Colors.grey),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: isSelected ? accentOrange : Colors.grey.shade600,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  }


  void openDatePickerBottomSheet({
    required BuildContext context,
    required Function(String) onDateSelected,
  }) async {

    DateTime initialDate = DateTime.now().subtract(const Duration(days: 365 * 18));

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900), // Earliest year
      lastDate: DateTime.now(),   // Cannot pick future dates
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFC67C4E),
              onPrimary: Colors.white,
              onSurface: Color(0xFF2D3A5F),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFC67C4E),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if(picked != null) {
      String formattedDate =
          "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      onDateSelected(formattedDate);
    }
    // if (picked != null) {
    //   // Format date as DD-MM-YYYY
    //   String formattedDate = "${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}";
    //   onDateSelected(formattedDate);
    // }
  }
