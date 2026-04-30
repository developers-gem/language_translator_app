import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app_routes.dart';
import '../widget/app_text_field.dart';
import '../widget/translation_button.dart';
import 'signup_controller.dart';

class SignUpView extends GetView<SignUpController> {

  const SignUpView({super.key});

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
                    const SizedBox(height: 20),

                    _buildLabel("DATE OF BIRTH"),

                    Obx(() => AppTextField(
                      controller: controller.dobController,
                      hint: 'YYYY-MM-DD',
                      readOnly: true,
                      onTap: () => openDatePickerBottomSheet(
                          context: context,
                          onDateSelected: (date) =>
                          controller.dobController.text = date),
                      errorText: controller.dobError.value,
                    )),

                    const SizedBox(height: 20),

                    _buildLabel("PASSWORD"),
                    Obx(() => AppTextField(
                      controller: controller.passwordController,
                      hint: '••••••••',
                      obscure: true,
                      errorText: controller.passwordError.value,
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

// class SignUpView extends GetView<SignUpController> {
//   const SignUpView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     // Define Theme Colors based on your existing palette
//     const primaryColor = Color(0xFFC67C4E); // Terracotta
//     const secondaryColor = Color(0xFF2D3A5F); // Navy
//     const bgColor = Color(0xFFF6E9DC); // Cream/Beige
//
//     return Scaffold(
//       backgroundColor: bgColor,
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             /// 1. CURVED HEADER SECTION
//             Stack(
//               children: [
//                 Container(
//                   height: 220,
//                   decoration: const BoxDecoration(
//                     color: secondaryColor,
//                     borderRadius: BorderRadius.only(
//                       bottomLeft: Radius.circular(60),
//                     ),
//                   ),
//                 ),
//                 Positioned.fill(
//                   child: SafeArea(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(12),
//                           decoration: BoxDecoration(
//                             color: Colors.white.withOpacity(0.9),
//                             shape: BoxShape.circle,
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.black.withOpacity(0.1),
//                                 blurRadius: 10,
//                                 spreadRadius: 2,
//                               )
//                             ],
//                           ),
//                           child: Image.asset(
//                             'assets/images/mainLogo.png',
//                             width: 80,
//                             height: 80,
//                           ),
//                         ),
//                         const SizedBox(height: 10),
//                         const Text(
//                           "Create Account",
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 22,
//                             fontWeight: FontWeight.bold,
//                             letterSpacing: 1.2,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//
//             /// 2. FORM SECTION
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 24),
//               child: Column(
//                 children: [
//                   const SizedBox(height: 30),
//
//                   /// SIGN UP & LOGIN LINK
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       const Text(
//                         'SIGN UP',
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.w900,
//                           color: secondaryColor,
//                         ),
//                       ),
//                       GestureDetector(
//                         onTap: () => Get.offNamed(AppRoutes.login),
//                         child: const Text(
//                           'Login Instead?',
//                           style: TextStyle(
//                             color: primaryColor,
//                             fontWeight: FontWeight.bold,
//                             decoration: TextDecoration.underline,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//
//                   const SizedBox(height: 25),
//
//                   /// NAME FIELD
//                   Obx(() => AppTextField(
//                     controller: controller.nameController,
//                     hint: 'Full Name',
//                     errorText: controller.nameError.value.isEmpty
//                         ? null
//                         : controller.nameError.value,
//                   )),
//
//                   const SizedBox(height: 15),
//
//                   /// EMAIL FIELD
//                   Obx(() => AppTextField(
//                     controller: controller.emailController,
//                     hint: 'Email Address',
//                     errorText: controller.emailError.value.isEmpty
//                         ? null
//                         : controller.emailError.value,
//                   )),
//
//                   const SizedBox(height: 20),
//
//                   /// GENDER SELECTION
//                   _buildGenderHeader(),
//                   Obx(() => Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Expanded(child: _genderTile("Male", "male")),
//                           Expanded(child: _genderTile("Female", "female")),
//                         ],
//                       ),
//                       if (controller.genderError.value.isNotEmpty)
//                         Padding(
//                           padding: const EdgeInsets.only(left: 16, top: 4),
//                           child: Text(controller.genderError.value,
//                               style: const TextStyle(
//                                   color: Colors.red, fontSize: 12)),
//                         ),
//                     ],
//                   )),
//
//                   const SizedBox(height: 20),
//
//                   /// DATE OF BIRTH FIELD
//                   Obx(() => AppTextField(
//                     controller: controller.dobController,
//                     hint: 'Date of Birth (Optional)',
//                     readOnly: true,
//                     errorText: controller.dobError.value.isEmpty
//                         ? null
//                         : controller.dobError.value,
//                     onTap: () => openDatePickerBottomSheet(
//                         context: context,
//                         onDateSelected: (date) =>
//                         controller.dobController.text = date),
//                   )),
//
//                   const SizedBox(height: 15),
//
//                   /// PASSWORD FIELD
//                   Obx(() => AppTextField(
//                     controller: controller.passwordController,
//                     hint: 'Password',
//                     obscure: true,
//                     errorText: controller.passwordError.value.isEmpty
//                         ? null
//                         : controller.passwordError.value,
//                   )),
//
//                   const SizedBox(height: 40),
//
//                   /// SIGN UP BUTTON
//                   Obx(() => SizedBox(
//                     width: double.infinity,
//                     height: 55,
//                     child: TranslationButton(
//                       title: "GET STARTED",
//                       isLoading: controller.isLoading.value,
//                       onTap: controller.isLoading.value
//                           ? null
//                           : () => controller.validateAndSubmit(),
//                     ),
//                   )),
//
//                   const SizedBox(height: 40),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   /// Date Picker Helper
//   void openDatePickerBottomSheet({
//     required BuildContext context,
//     required Function(String) onDateSelected,
//   }) async {
//     DateTime initialDate = DateTime.now().subtract(const Duration(days: 365 * 18));
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: initialDate,
//       firstDate: DateTime(1900),
//       lastDate: DateTime.now(),
//       builder: (context, child) {
//         return Theme(
//           data: Theme.of(context).copyWith(
//             colorScheme: const ColorScheme.light(
//               primary: Color(0xFFC67C4E),
//               onPrimary: Colors.white,
//               onSurface: Color(0xFF2D3A5F),
//             ),
//           ),
//           child: child!,
//         );
//       },
//     );
//
//     if (picked != null) {
//       String formattedDate =
//           "${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}";
//       onDateSelected(formattedDate);
//     }
//   }
//
//   Widget _buildGenderHeader() {
//     return Align(
//       alignment: Alignment.centerLeft,
//       child: RichText(
//         text: TextSpan(
//           text: "Gender ",
//           style: const TextStyle(
//               fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2D3A5F)),
//           children: [
//             TextSpan(
//               text: "(Optional)",
//               style: TextStyle(
//                   fontSize: 12,
//                   color: Colors.grey.shade600,
//                   fontWeight: FontWeight.normal),
//             ),
//           ],
//         ),
//       ).marginOnly(left: 8, bottom: 8),
//     );
//   }
//
//   Widget _genderTile(String title, String value) {
//     const primaryColor = Color(0xFFC67C4E);
//     return GestureDetector(
//       onTap: () => controller.selectGender(value),
//       child: Obx(() => Container(
//         padding: const EdgeInsets.symmetric(vertical: 8),
//         margin: const EdgeInsets.symmetric(horizontal: 5),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(
//             color: controller.selectedGender.value == value
//                 ? primaryColor
//                 : Colors.grey.shade300,
//             width: 1.5,
//           ),
//           color: controller.selectedGender.value == value
//               ? primaryColor.withOpacity(0.1)
//               : Colors.white,
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               controller.selectedGender.value == value
//                   ? Icons.check_circle
//                   : Icons.circle_outlined,
//               size: 18,
//               color: controller.selectedGender.value == value
//                   ? primaryColor
//                   : Colors.grey,
//             ),
//             const SizedBox(width: 8),
//             Text(
//               title,
//               style: TextStyle(
//                 fontWeight: controller.selectedGender.value == value
//                     ? FontWeight.bold
//                     : FontWeight.normal,
//                 color: controller.selectedGender.value == value
//                     ? primaryColor
//                     : Colors.black54,
//               ),
//             ),
//           ],
//         ),
//       )),
//     );
//   }
// }
// class SignUpView extends GetView<SignUpController> {
//   const SignUpView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF6E9DC),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 24),
//           child: Column(
//             children: [
//               const SizedBox(height: 40),
//
//               /// 1. LOGO
//               Container(
//                 width: 120,
//                 height: 120,
//                 decoration: const BoxDecoration(shape: BoxShape.circle),
//                 child: Image.asset('assets/images/mainLogo.png'),
//               ),
//
//               const SizedBox(height: 30),
//
//               /// 2. HEADER TITLE & LOGIN LINK
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Text(
//                     'SIGN UP',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: Color(0xFF2D3A5F),
//                     ),
//                   ).marginOnly(left: 10),
//                   GestureDetector(
//                     onTap: () => Get.offNamed(AppRoutes.login),
//                     child: const Text(
//                       'Already Account | Login',
//                       style: TextStyle(
//                         color: Color(0xFF2D3A5F),
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ).marginOnly(right: 10),
//                 ],
//               ),
//
//               const SizedBox(height: 15),
//
//               /// 3. NAME FIELD
//               Obx(() => AppTextField(
//                 controller: controller.nameController,
//                 hint: 'Name',
//                 errorText: controller.nameError.value.isEmpty ? null : controller.nameError.value,
//               )),
//
//               const SizedBox(height: 12),
//
//               /// 4. EMAIL FIELD
//               Obx(() => AppTextField(
//                 controller: controller.emailController,
//                 hint: 'Email',
//                 errorText: controller.emailError.value.isEmpty ? null : controller.emailError.value,
//               )),
//
//               const SizedBox(height: 15),
//
//               /// 5. GENDER SELECTION (Optional)
//               _buildGenderHeader(),
//               Obx(() => Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Expanded(child: _genderTile("Male", "male")),
//                       Expanded(child: _genderTile("Female", "female")),
//                     ],
//                   ),
//                   if (controller.genderError.value.isNotEmpty)
//                     Padding(
//                       padding: const EdgeInsets.only(left: 16, top: 4),
//                       child: Text(controller.genderError.value,
//                           style: const TextStyle(color: Colors.red, fontSize: 12)),
//                     ),
//                 ],
//               )),
//
//               const SizedBox(height: 15),
//
//               /// 6. DATE OF BIRTH FIELD
//               Obx(() => AppTextField(
//                 controller: controller.dobController,
//                 hint: 'Date of Birth (Optional)',
//                 readOnly: true,
//                 errorText: controller.dobError.value.isEmpty ? null : controller.dobError.value,
//                 onTap: () => openDatePickerBottomSheet(
//                     context: context,
//                     onDateSelected: (date) => controller.dobController.text = date
//                 ),
//               )),
//
//               const SizedBox(height: 12),
//
//               /// 7. PASSWORD FIELD
//               Obx(() => AppTextField(
//                 controller: controller.passwordController,
//                 hint: 'Password',
//                 obscure: true,
//                 errorText: controller.passwordError.value.isEmpty ? null : controller.passwordError.value,
//               )),
//
//               const SizedBox(height: 30),
//
//               /// 8. SIGN UP BUTTON
//               Obx(() => TranslationButton(
//                 title: "SIGN UP",
//                 isLoading: controller.isLoading.value,
//                 onTap: controller.isLoading.value
//                     ? null
//                     : () => controller.validateAndSubmit(),
//               )),
//
//               const SizedBox(height: 40),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//
//

  void openDatePickerBottomSheet({
    required BuildContext context,
    required Function(String) onDateSelected,
  }) async {
    // Current date to start with
    DateTime initialDate = DateTime.now().subtract(const Duration(days: 365 * 18)); // Default to 18 years ago

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900), // Earliest year
      lastDate: DateTime.now(),   // Cannot pick future dates
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFC67C4E), // Header background color
              onPrimary: Colors.white,    // Header text color
              onSurface: Color(0xFF2D3A5F), // Body text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFC67C4E), // Button text color
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      // Format date as DD-MM-YYYY
      String formattedDate = "${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}";
      onDateSelected(formattedDate);
    }
  }
