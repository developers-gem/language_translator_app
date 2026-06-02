// app_text_field.dart
import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final String? errorText;
  final bool obscure;
  final VoidCallback? onTap;
  final bool readOnly;
  final Widget? suffixIcon;

  const AppTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.errorText,
    this.obscure = false,
    this.onTap,
    this.readOnly = false,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          obscureText: obscure,
          onTap: onTap,
          readOnly: readOnly,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: suffixIcon,
          ),
        ),

        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              errorText!,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }
}
// import 'package:flutter/material.dart';
//
// class AppTextField extends StatelessWidget { // <--- Must match exactly
//   final TextEditingController controller;
//   final String hint;
//   final String? errorText;
//   final bool obscure;
//   final VoidCallback? onTap;
//   final bool readOnly;
//   final Widget? suffixIcon;
//   const AppTextField({
//     super.key,
//     required this.controller,
//     required this.hint,
//     this.errorText,
//     this.obscure = false,
//     this.onTap,
//     this.readOnly = false,
//     this.suffixIcon,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         TextField(
//           controller: controller,
//           obscureText: obscure,
//           onTap: onTap,
//           readOnly: readOnly,
//           decoration: InputDecoration(
//             hintText: hint,
//             suffixIcon: suffixIcon,
//             // Add your styling here
//           ),
//         ),
//         if (errorText != null)
//           Text(
//             errorText!,
//             style: const TextStyle(color: Colors.red, fontSize: 12),
//           ),
//       ],
//     );
//   }
// }