import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app_routes.dart';
import '../widget/app_text_field.dart';
import '../widget/translation_button.dart';
import 'login_controller.dart';

class LoginView extends StatefulWidget {

  @override
  State<LoginView> createState() => _LoginViewState();

}

class _LoginViewState extends State<LoginView> {
  late final LoginController controller;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<LoginController>()) {
      controller = Get.find<LoginController>();
    } else {
      controller = Get.put(LoginController());
    }
  }

  @override
  void dispose() {

    // if (Get.isRegistered<LoginController>()) {
    //   Get.delete<LoginController>();
    // }

    // controller.emailController.dispose();
    // controller.passwordController.dispose();

    controller.disposeControllers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.white.withOpacity(0.2), width: 2),
                          ),
                          child: CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Image.asset('assets/images/mainLogo.png',
                                  fit: BoxFit.contain),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "Welcome Back",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        "Please sign in to continue",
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
                    _buildLabel("EMAIL ADDRESS"),
                    Obx(() => AppTextField(
                      controller: controller.emailController,
                      hint: 'example@mail.com',
                      errorText: controller.emailError.value,
                    )),
                    const SizedBox(height: 25),

                    _buildLabel("PASSWORD"),
                    Obx(() => AppTextField(
                      controller: controller.passwordController,
                      hint: '••••••••',
                      obscure: !controller.isPasswordVisible.value,  // Shows password when true
                      errorText: controller.passwordError.value,
                      suffixIcon: IconButton(
                        icon: Icon(
                          controller.isPasswordVisible.value ? Icons.visibility : Icons.visibility_off,
                          color: Colors.grey.shade600,
                        ),
                        onPressed: () {
                          setState(() {
                            //controller.isPasswordVisible.value  = !controller.isPasswordVisible.value;  // Toggle
                            controller.isPasswordVisible.toggle();
                          });
                        },
                      ),
                    )),
                    // Obx(() => AppTextField(
                    //   controller: controller.passwordController,
                    //   hint: '••••••••',
                    //   obscure: true,
                    //   errorText: controller.passwordError.value,
                    //   onTap: ,
                    // )),

                    /// FORGOT PASSWORD
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {

                          Get.offAndToNamed(AppRoutes.forgotpassword);
                          //Get.toNamed(AppRoutes.forgotpassword);

                        },
                        child: Text(
                          "Forgot Password?",
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    /// LOGIN BUTTON
                    Obx(() => TranslationButton(
                      isLoading: controller.isLoading.value,
                      title: "SIGN IN",
                      onTap: controller.isLoading.value
                          ? null
                          : () => controller.validateAndSubmit(),
                    )),

                    const SizedBox(height: 20),

                    /// GUEST LOGIN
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
                const Text("Don't have an account? ",
                    style: TextStyle(color: Colors.grey)),
                GestureDetector(
                  onTap: () => Get.offNamed(AppRoutes.signup),
                  child: const Text(
                    "Sign Up",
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

// class LoginView extends GetView<LoginController> {
//   const LoginView({super.key});
//   @override
//   Widget build(BuildContext context) {
//     const primaryNavy = Color(0xFF1565C0);
//     const accentOrange = Color(0xFFC67C4E);
//     const softBg = Color(0xFFF8F9FD);
//
//     return Scaffold(
//       backgroundColor: softBg,
//       body: SingleChildScrollView(
//         physics: const BouncingScrollPhysics(),
//         child: Column(
//           children: [
//             /// 1. CURVED HEADER SECTION
//             Stack(
//               children: [
//                 Container(
//                   height: 300,
//                   width: double.infinity,
//                   decoration: const BoxDecoration(
//                     color: primaryNavy,
//                     borderRadius: BorderRadius.only(
//                       bottomLeft: Radius.circular(50),
//                       bottomRight: Radius.circular(50),
//                     ),
//                   ),
//                 ),
//                 SafeArea(
//                   child: Column(
//                     children: [
//                       const SizedBox(height: 30),
//                       Center(
//                         child: Container(
//                           padding: const EdgeInsets.all(4),
//                           decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             border: Border.all(
//                                 color: Colors.white.withOpacity(0.2), width: 2),
//                           ),
//                           child: CircleAvatar(
//                             radius: 50,
//                             backgroundColor: Colors.white,
//                             child: Padding(
//                               padding: const EdgeInsets.all(12.0),
//                               child: Image.asset('assets/images/mainLogo.png',
//                                   fit: BoxFit.contain),
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                       const Text(
//                         "Welcome Back",
//                         style: TextStyle(
//                           fontSize: 32,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.white,
//                           letterSpacing: 1,
//                         ),
//                       ),
//                       Text(
//                         "Please sign in to continue",
//                         style: TextStyle(
//                           fontSize: 14,
//                           color: Colors.white.withOpacity(0.7),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//
//             /// 2. FLOATING FORM SECTION
//             Transform.translate(
//               offset: const Offset(0, -40),
//               child: Container(
//                 margin: const EdgeInsets.symmetric(horizontal: 24),
//                 padding: const EdgeInsets.all(24),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(30),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.06),
//                       blurRadius: 20,
//                       offset: const Offset(0, 10),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildLabel("EMAIL ADDRESS"),
//                     Obx(() => AppTextField(
//                       controller: controller.emailController,
//                       hint: 'example@mail.com',
//                       errorText: controller.emailError.value,
//                     )),
//                     const SizedBox(height: 25),
//
//                     _buildLabel("PASSWORD"),
//                     Obx(() => AppTextField(
//                       controller: controller.passwordController,
//                       hint: '••••••••',
//                       obscure: true,
//                       errorText: controller.passwordError.value,
//                     )),
//
//                     /// FORGOT PASSWORD
//                     Align(
//                       alignment: Alignment.centerRight,
//                       child: TextButton(
//                         onPressed: () {
//
//                           Get.offAndToNamed(AppRoutes.forgotpassword);
//
//                         },
//                         child: Text(
//                           "Forgot Password?",
//                           style: TextStyle(
//                             color: Colors.grey.shade600,
//                             fontSize: 13,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//
//                     /// LOGIN BUTTON
//                     Obx(() => TranslationButton(
//                       isLoading: controller.isLoading.value,
//                       title: "SIGN IN",
//                       onTap: controller.isLoading.value
//                           ? null
//                           : () => controller.validateAndSubmit(),
//                     )),
//
//                     const SizedBox(height: 20),
//
//                     /// GUEST LOGIN
//                     SizedBox(
//                       width: double.infinity,
//                       child: TextButton(
//                         onPressed: () {
//                           Get.offAllNamed(AppRoutes.home,
//
//                             arguments: {
//                               'isPremium': false,
//                               // 'userName': 'John Doe',
//                               // 'userLanguage': 'Yoruba',
//                             },
//                           );
//
//
//                         //   if (Get.arguments != null) {
//                         //     isPremium = Get.arguments['isPremium'] ?? false;
//                         //     userName = Get.arguments['userName'] ?? "Guest";
//                         //   }
//                         },
//                         child: const Text(
//                           "Continue as Guest",
//                           style: TextStyle(
//                             color: accentOrange,
//                             fontWeight: FontWeight.bold,
//                             fontSize: 15,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//
//             /// 3. FOOTER SECTION
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Text("Don't have an account? ",
//                     style: TextStyle(color: Colors.grey)),
//                 GestureDetector(
//                   onTap: () => Get.offNamed(AppRoutes.signup),
//                   child: const Text(
//                     "Sign Up",
//                     style: TextStyle(
//                         color: accentOrange, fontWeight: FontWeight.bold),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 50),
//           ],
//         ),
//       ),
//     );
//   }
//   /// Label helper to keep UI clean and consistent
//   Widget _buildLabel(String text) {
//     return Padding(
//       padding: const EdgeInsets.only(left: 4, bottom: 8),
//       child: Text(
//         text,
//         style: TextStyle(
//           fontSize: 11,
//           fontWeight: FontWeight.w800,
//           color: Colors.grey.shade500,
//           letterSpacing: 1.2,
//         ),
//       ),
//     );
//   }
// }