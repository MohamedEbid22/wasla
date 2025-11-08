import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waslaa/controller/Auth/LoginController.dart';
import 'package:waslaa/core/class/handlingdataview.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/widget/Auth/AppBar_Auth.dart';
import 'package:waslaa/view/widget/Auth/Button_Auth.dart';
import 'package:waslaa/view/widget/Auth/GoogleButton.dart';
import 'package:waslaa/view/widget/Auth/Line.dart';
import 'package:waslaa/view/widget/Auth/TextForm_Auth.dart';
import 'package:waslaa/view/widget/Auth/Text_Auth.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final LoginController controller = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppBarAuth(
        text: "تسجيل الدخول",
        size: 30,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.r),
        child: Center(
          child: Obx(
            () => HandlingDataView(
              statusRequest: controller.statusRequest.value,
              widget: SingleChildScrollView(
                child: Form(
                  key: controller.formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 30.h),
                      const TextAuth(text: "البريد الالكتروني", size: 16),
                      SizedBox(height: 10.h),
                      TextFormAuth(
                        controller: controller.usernameController,
                        isNum: false,
                        text: "@gmail.com",
                        suffixIcon: const Icon(Icons.email_outlined,
                            color: AppColors.secondaryColor),
                        valed: controller.validateUsername,
                      ),
                      SizedBox(height: 20.h),
                      const TextAuth(text: "كلمة السر", size: 16),
                      SizedBox(height: 10.h),
                      Obx(
                        () => TextFormAuth(
                          controller: controller.passwordController,
                          text: "..........",
                          obscureText: !controller.isPasswordVisible.value,
                          suffixIcon: IconButton(
                            icon: Icon(
                                controller.isPasswordVisible.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: AppColors.secondaryColor),
                            onPressed: () {
                              controller.isPasswordVisible.value =
                                  !controller.isPasswordVisible.value;
                            },
                          ),
                          valed: controller.validatePassword,
                          isNum: false,
                        ),
                      ),
                      SizedBox(height: 15.h),
                      RichText(
                        text: TextSpan(
                          text: "هل نسيت كلمة السر؟",
                          style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.secondaryColor,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Get.toNamed("/Forgetpassword");
                            },
                        ),
                      ),
                      SizedBox(height: 50.h),
                      ButtonAuth(
                        onPressed: () {
                          controller.login();
                        },
                        text: "تسجيل الدخول",
                      ),
                      SizedBox(height: 20.h),
                      const Line(),
                      SizedBox(height: 20.h),
                      GoogleButton(),
                      SizedBox(height: 40.h),
                      Center(
                        child: Text.rich(
                          TextSpan(
                            text: "إذا لم يكن لديك حساب ",
                            style: TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 14.sp,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: "إنشاء حساب",
                                style: const TextStyle(
                                  fontFamily: 'Tajawal',
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.secondaryColor,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    Get.toNamed("/Signup");
                                  },
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      TextButton(
                        onPressed: () async {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('isOnboardingCompleted', true);
                          await prefs.setBool('isLoginCompleted', true);
                          Get.offAllNamed(
                              '/HomeScreen'); // الانتقال إلى الشاشة الرئيسية
                        },
                        child: Text(
                          "تخطي",
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColors.secondaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
