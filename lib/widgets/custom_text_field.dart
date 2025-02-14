import 'package:flutter/material.dart';
import '../colors.dart'; // Import warna dari AppColors

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool obscureText;
  final Widget? suffixIcon;

  const CustomTextField({
    Key? key,
    required this.controller,
    required this.label,
    this.obscureText = false,
    this.suffixIcon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      cursorColor: AppColors.text,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: AppColors.placeholderText,
          fontFamily: 'Poppins',
          fontSize: 14,
        ),
        filled: true, // Aktifkan background
        fillColor: AppColors.placeholderBackground,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.placeholderBackground, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.darkGrey, width: 1),
        ),
        suffixIcon: suffixIcon, // Bisa diisi dengan ikon custom
      ),
    );
  }
}