import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:waslaa/core/constant/Colors.dart';

class ServiceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ServiceTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: CircleAvatar(
            radius: 30.r,
            backgroundColor: const Color.fromARGB(255, 236, 236, 236),
            child: Icon(
              icon,
              size: 27.sp,
              color: const Color.fromARGB(255, 74, 74, 74),
            ),
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.sp,
            color: AppColors.textcolorhome,
          ),
        ),
      ],
    );
  }
}
