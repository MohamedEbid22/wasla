import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Auth/ForgetPassController.dart';
import 'package:waslaa/core/class/handlingdataview.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/widget/Auth/AppBar_Auth.dart';
import 'package:waslaa/view/widget/Auth/BackToLogin.dart';
import 'package:waslaa/view/widget/Auth/Button_Auth.dart';
import 'package:waslaa/view/widget/Auth/TextForm_Auth.dart';

class Forgetpassword extends StatelessWidget {
  const Forgetpassword({super.key});

  @override
  Widget build(BuildContext context) {
    Forgetpasscontroller controller = Get.put(Forgetpasscontroller());

    return Scaffold(
        appBar: AppBarAuth(text: "نسيت كلمة المرور", size: 27),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
          child: Obx(
            () => HandlingDataView(
              statusRequest: controller.statusRequest.value,
              widget: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SingleChildScrollView(
                    child: Form(
                      key: controller.formKey, // استخدام الخاصية العامة هنا
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(height: 20.h),
                          Text(
                            "سيتم التحقق أولاً من البريد الإلكتروني وبعدها ستتمكن من إنشاء كلمة مرور جديدة\n \n ادخل عنوان البريد الإلكتروني المسجل",
                            style: TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 15.sp,
                              color: AppColors.textcolor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 40.h),
                          // Email Input Field
                          TextFormAuth(
                            controller: controller.emailController,
                            isNum: false,
                            valed: (value) {
                              return controller.validateEmail(value);
                            },
                            suffixIcon: const Icon(
                              Icons.email_outlined,
                              color: AppColors.secondaryColor,
                            ),
                            text: "@gmail.com",
                          ),
                          SizedBox(height: 35.h),
                          // Submit Button
                          ButtonAuth(
                            onPressed: () {
                              controller.send(); // استدعاء الدالة هنا
                            },
                            text: "ارسال",
                          ),
                          SizedBox(height: 30.h),
                        ],
                      ),
                    ),
                  ),
                  // Back to Login positioned at the bottom
                  BackToLogin(),
                ],
              ),
            ),
          ),
        ));
  }
}
