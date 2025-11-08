import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TextAuth extends StatelessWidget {
  const TextAuth({super.key, required this.text, required this.size});
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight, // Align text to the right
      child: Text(
        text + "  ",
        style: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: size.sp,
          color: Colors.black,
        ),
      ),
    );
  }
}
