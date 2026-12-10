import 'package:flutter/material.dart';
import 'package:freshapp/core/theme/colors.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;

  final FocusNode? focusNode;
  final Function(String)? onChanged;

  final bool hasError;

  const AppTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.focusNode,
    this.onChanged,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      obscureText: obscureText,
      keyboardType: keyboardType,
      cursorColor: Colors.black54,
      cursorHeight: 20,
      decoration: InputDecoration(
        hintText: hintText,

        // ✅ Dynamic hint color
        hintStyle: TextStyle(
          fontSize: 13,
          color: hasError ? Colors.red : Colors.black54,
        ),

        prefixIcon: prefixIcon != null
            ? IconTheme(
          data: IconThemeData(
            color: hasError ? Colors.red : Colors.black54,
          ),
          child: prefixIcon!,
        )
            : null,

        suffixIcon: suffixIcon,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),

        // ✅ Normal border
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: hasError ? Colors.red : Colors.black54,
            width: 1.5,
          ),
        ),

        // ✅ Focused border
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: hasError ? Colors.red : AppColors.secondary,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
