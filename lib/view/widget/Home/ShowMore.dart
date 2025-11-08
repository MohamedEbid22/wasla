import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:waslaa/core/constant/Colors.dart';

class Showmore extends StatelessWidget {
  const Showmore({super.key, required this.onTap, required this.text});
  final Function()? onTap;
  final String text;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textcolorhome,
            ),
          ),
          Icon(
            Icons.arrow_drop_down_outlined,
            size: 30.sp,
            color: const Color.fromARGB(255, 74, 74, 74),
          ),
        ],
      ),
    );
  }
}
