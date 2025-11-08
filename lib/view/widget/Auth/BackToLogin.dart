import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:waslaa/core/constant/Colors.dart';

class BackToLogin extends StatefulWidget {
  const BackToLogin({super.key});

  @override
  State<BackToLogin> createState() => _BacktologinState();
}

class _BacktologinState extends State<BackToLogin> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton(
          onPressed: () {
            Get.offAllNamed('/LoginScreen'); // Navigate to login page
          },
          child: Text(
            "تسجيل الدخول",
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.primaryColor, // Button color
            ),
          ),
        ),
        Text(
          "هل لديك حساب بالفعل؟ ",
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.textcolor,
          ),
        ),
      ],
    );
  }
}
