// app_text_field.dart
import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget { // <--- Must match exactly
  final TextEditingController controller;
  final String hint;
  final String? errorText;
  final bool obscure;
  final VoidCallback? onTap;
  final bool readOnly;

  const AppTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.errorText,
    this.obscure = false,
    this.onTap,
    this.readOnly = false,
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
            // Add your styling here
          ),
        ),
        if (errorText != null)
          Text(
            errorText!,
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
      ],
    );
  }
}