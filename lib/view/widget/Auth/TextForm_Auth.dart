import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:waslaa/core/constant/Colors.dart';

class TextFormAuth extends StatelessWidget {
  const TextFormAuth({
    super.key,
    this.obscureText,
    required this.isNum,
    required this.valed,
    this.onsaved,
    required this.suffixIcon,
    required this.text,
    this.controller,
  });

  final bool? obscureText;
  final bool isNum;
  final String? Function(String?) valed;
  final Function(String?)? onsaved;
  final String text;
  final Widget? suffixIcon;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      obscureText: obscureText ?? false,
      keyboardType: isNum
          ? TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      validator: valed,
      onSaved: onsaved,
      controller: controller,
      decoration: InputDecoration(
        border: InputBorder.none,
        suffixIcon: suffixIcon,
        hintText: text,
        hintStyle: TextStyle(fontWeight: FontWeight.bold),
        filled: true,
        fillColor: const Color.fromARGB(172, 240, 240, 240),
        focusColor: AppColors.secondaryColor,
        enabledBorder: OutlineInputBorder(
          borderSide:
              const BorderSide(color: Color.fromARGB(255, 255, 255, 255)),
          borderRadius: BorderRadius.circular(15.r),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: AppColors.secondaryColor,
          ),
          borderRadius: BorderRadius.circular(15.r),
        ),
      ),
      style: TextStyle(
        fontFamily: 'Tajawal',
        fontSize: 16.sp,
        color: const Color.fromARGB(255, 98, 98, 98),
      ),
      cursorColor: const Color.fromARGB(255, 98, 98, 98),
    );
  }
}
