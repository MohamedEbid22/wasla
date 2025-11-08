import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:waslaa/core/constant/Colors.dart';

class CurveHome extends StatelessWidget {
  const CurveHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.bottomCenter,
      height: 15.h,
      width: double.infinity,
      color: AppColors.primaryColor,
      child: Container(
        height: 15,
        decoration: BoxDecoration(
          color: Color.fromARGB(255, 255, 255, 255),
          borderRadius: BorderRadius.vertical(
            top: Radius.elliptical(MediaQuery.of(context).size.width, 90.0.r),
          ),
        ),
      ),
    );
  }
}
