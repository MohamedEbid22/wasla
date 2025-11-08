import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:waslaa/core/constant/Colors.dart';

class IconDownProjectCard extends StatelessWidget {
  const IconDownProjectCard(
      {super.key, required this.text, required this.icon});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 13.sp,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(width: 5.w),
        Icon(
          icon,
          size: 14.sp,
          color: AppColors.secondaryColor,
        ),
      ],
    );
  }
}
