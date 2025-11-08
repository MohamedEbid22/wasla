import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RadioTypeUser extends StatelessWidget {
  const RadioTypeUser(
      {super.key,
      required this.onTap,
      required this.color,
      required this.color2,
      required this.icon,
      required this.color3,
      required this.text,
      required this.color4});
  final Function()? onTap;
  final Color? color;
  final Color? color2;
  final IconData icon;
  final Color? color3;
  final String text;
  final Color? color4;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, // Tap to select this type
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 10.w),
        margin: EdgeInsets.symmetric(horizontal: 8.w),
        decoration: BoxDecoration(
          color: color, // Highlight if selected
          border: Border.all(
            color: color2!,
          ),
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 30.sp,
              color: color3,
            ),
            SizedBox(height: 5.h),
            Text(
              text,
              style: TextStyle(fontSize: 16.sp, color: color4),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
