import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:language_translator_app/password/ForgotPasswordController.dart';
import '../app_routes.dart';
import '../widget/app_text_field.dart';
import '../widget/translation_button.dart';

class ForgotPasswordView extends GetView<ForgotPasswordController> {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    // Theme Colors
    // const primaryNavy = Color(0xFF2D3A5F);
    const primaryNavy = Color(0xFF1565C0);
    const accentOrange = Color(0xFFC67C4E);
    const softBg = Color(0xFFF8F9FD);


    final isLoading = false.obs; 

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
                  height: 300,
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
                      const SizedBox(height: 30),
                      Center(
                        child:Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.white.withOpacity(0.2), width: 2),
                          ),
                          child:CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Image.asset('assets/images/mainLogo.png',
                                  fit: BoxFit.contain),
                            ),
                            // Icon(
                            //   Icons.lock_reset_rounded,
                            //   size: 50,
                            //   color: primaryNavy,
                            // ),

                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "Forgot Password",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Text(
                          "Enter your email address to receive a password reset link",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),

                // Back Button
                // SafeArea(
                //   child: IconButton(
                //     icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                //     onPressed: () => Get.back(),
                //   ).marginOnly(left: 10, top: 10),
                // ),
              ],
            ),

            /// 2. FLOATING FORM SECTION
            Transform.translate(
              offset: const Offset(0, -40),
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
                    const SizedBox(height: 10),
                    _buildLabel("EMAIL ADDRESS"),
                    AppTextField(
                      controller: controller.emailController,
                      hint: 'example@mail.com',
                      // errorText: controller.emailError.value,
                    ),
                    const SizedBox(height: 35),



                    /// SEND BUTTON
                    Obx(() => TranslationButton(
                          isLoading: isLoading.value,
                          title: "SEND RESET LINK",
                          onTap: controller.isLoading.value
                              ? null
                              : () {
                                      controller.sendResetLink();
                                },
                        )),

                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),

            /// 3. FOOTER SECTION
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Remember your password? ",
                    style: TextStyle(color: Colors.grey)),
                GestureDetector(
                  onTap: () => Get.offAllNamed(AppRoutes.login),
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

  /// Label helper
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
}