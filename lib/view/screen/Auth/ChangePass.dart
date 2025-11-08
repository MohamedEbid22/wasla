import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Auth/ChangepassController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/widget/Auth/AppBar_Auth.dart';
import 'package:waslaa/view/widget/Auth/Button_Auth.dart';
import 'package:waslaa/view/widget/Auth/TextForm_Auth.dart';
import 'package:waslaa/view/widget/Auth/Text_Auth.dart';

class Changepasswoed extends StatelessWidget {
  const Changepasswoed({super.key});

  @override
  Widget build(BuildContext context) {
    final Changepasscontroller controller = Get.put(Changepasscontroller());

    return Scaffold(
      appBar: const AppBarAuth(
        text: 'كلمة المرور جديدة',
        size: 29,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        child: SingleChildScrollView(
          child: Form(
            key: controller.formKey,
            child: Column(
              children: [
                Text(
                  "من فضلك اقم ب إنشاء كلمة مرور جديدة.",
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: AppColors.textcolor,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 30.h),
                const TextAuth(text: "ادخل كلمة السر", size: 16),
                SizedBox(height: 10.h),
                TextFormAuth(
                  isNum: false,
                  obscureText: true,
                  valed: controller.validatePassword,
                  onsaved: (value) {
                    controller.passwordController.text = value ?? '';
                  },
                  suffixIcon: const Icon(Icons.visibility_outlined,
                      color: AppColors.secondaryColor),
                  text: "",
                ),
                SizedBox(height: 20.h),
                const TextAuth(text: "تاكيد كلمة السر", size: 16),
                SizedBox(height: 10.h),
                TextFormAuth(
                    isNum: false,
                    obscureText: true,
                    valed: controller.validateConfirmPassword,
                    onsaved: (value) {
                      controller.confirmPasswordController.text = value ?? '';
                    },
                    suffixIcon: const Icon(Icons.visibility_outlined,
                        color: AppColors.secondaryColor),
                    text: ""),
                SizedBox(height: 30.h),
                ButtonAuth(
                  onPressed: controller.submitForm,
                  text: "اكمل",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
