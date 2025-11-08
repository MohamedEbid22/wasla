import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:waslaa/core/constant/Colors.dart';

class ButtonAuth extends StatelessWidget {
  const ButtonAuth({super.key, required this.onPressed, required this.text});
  final void Function()? onPressed;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.secondaryColor, // Set background color
        foregroundColor: Colors.white, // Set text color
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 10.h),
        child: Text(
          text,
          style: TextStyle(
              fontFamily: 'Tajawal', // Use Tajawal font
              fontSize: 19.sp, // Responsive font size
              fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
