import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:waslaa/core/constant/Colors.dart';

class SearchBarWADG extends StatelessWidget {
  const SearchBarWADG(
      {super.key,
      required this.controller,
      required this.onChanged,
      required this.text});
  final TextEditingController? controller;
  final Function(String)? onChanged;
  final String text;

  @override
  Widget build(BuildContext context) {
    return TextField(
      textAlign: TextAlign.right, // Align text to the right
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: text, // Arabic text for the hint
        hintTextDirection:
            TextDirection.rtl, // Align hint text for Arabic direction
        filled: true,
        fillColor: const Color.fromARGB(255, 236, 236, 236),
        prefixIcon: const Icon(
          Icons.search,
          color: AppColors.secondaryColor,
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: Color.fromARGB(
                255, 236, 236, 236), // تغيير اللون بناءً على التفاعل أو الكتابة
          ),
          borderRadius: BorderRadius.circular(15.r),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: AppColors.secondaryColor, // الحواف عند التفاعل
          ),
          borderRadius: BorderRadius.circular(15.r),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.r),
        ),
      ),
    );
  }
}
