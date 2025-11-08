import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Auth/SignupController.dart';
import 'package:waslaa/core/class/handlingdataview.dart';
import 'package:waslaa/core/class/statusrequest.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/widget/Auth/AppBar_Auth.dart';
import 'package:waslaa/view/widget/Auth/BackToLogin.dart';
import 'package:waslaa/view/widget/Auth/Button_Auth.dart';
import 'package:waslaa/view/widget/Auth/RadioTypeUser.dart';
import 'package:waslaa/view/widget/Auth/TextForm_Auth.dart';
import 'package:waslaa/view/widget/Auth/Text_Auth.dart';
import 'package:waslaa/view/widget/Auth/_SpecialtyDropdown.dart';

class Signup extends StatelessWidget {
  const Signup({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(SignupController());

    return Scaffold(
      appBar: const AppBarAuth(text: "إنشاء حساب", size: 30),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.r),
        child: Center(
          child: GetBuilder<SignupController>(
            builder: (controller) => HandlingDataView(
              statusRequest: controller.statusRequest!,
              widget: SingleChildScrollView(
                child: Form(
                  key: controller.formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 35.h),
                      const TextAuth(text: "اسم المستخدم", size: 16),
                      SizedBox(height: 5.h),
                      TextFormAuth(
                        controller: controller.usernameController,
                        isNum: false,
                        text: "",
                        suffixIcon: const Icon(
                          Icons.person_outline_rounded,
                          color: AppColors.secondaryColor,
                        ),
                        valed: controller.validateUsername,
                        onsaved: (value) {
                          controller.usernameController.text = value ?? '';
                        },
                      ),
                      SizedBox(height: 20.h),
                      GetBuilder<SignupController>(
                        builder: (controller) {
                          return Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  Expanded(
                                    child: RadioTypeUser(
                                      onTap: () => controller.selectUserType(1),
                                      color: controller.userType == 1
                                          ? AppColors.secondaryColor
                                          : Colors.white,
                                      color2: controller.userType == 1
                                          ? AppColors.secondaryColor
                                          : Colors.grey,
                                      icon: Icons.person_outline_outlined,
                                      color3: controller.userType == 1
                                          ? Colors.white
                                          : AppColors.textcolor,
                                      text: "مقدم خدمة",
                                      color4: controller.userType == 1
                                          ? Colors.white
                                          : AppColors.textcolor,
                                    ),
                                  ),
                                  Expanded(
                                    child: RadioTypeUser(
                                      onTap: () => controller.selectUserType(2),
                                      color: controller.userType == 2
                                          ? AppColors.secondaryColor
                                          : Colors.white,
                                      color2: controller.userType == 2
                                          ? AppColors.secondaryColor
                                          : Colors.grey,
                                      icon: Icons.work_outline_rounded,
                                      color3: controller.userType == 2
                                          ? Colors.white
                                          : AppColors.textcolor,
                                      text: "طالب خدمة",
                                      color4: controller.userType == 2
                                          ? Colors.white
                                          : AppColors.textcolor,
                                    ),
                                  ),
                                ],
                              ),
                              if (controller.userType == 2) ...[
                                SizedBox(height: 20.h),
                                const TextAuth(
                                  text: "اختر تخصصك و المسمي الوظيفي",
                                  size: 16,
                                ),
                                SizedBox(height: 20.h),
                                SpecialtyDropdown(controller: controller),
                              ],
                              if (controller.userType == 1) ...[
                                SizedBox(height: 20.h),
                                const TextAuth(
                                  text: "اختر نوع الخدمة",
                                  size: 16,
                                ),
                                SizedBox(height: 20.h),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    Expanded(
                                      child: RadioTypeUser(
                                        onTap: () =>
                                            controller.selectServiceType(1),
                                        color: controller.serviceType == 1
                                            ? AppColors.secondaryColor
                                            : Colors.white,
                                        color2: controller.serviceType == 1
                                            ? AppColors.secondaryColor
                                            : Colors.grey,
                                        icon: Icons.person,
                                        color3: controller.serviceType == 1
                                            ? Colors.white
                                            : AppColors.textcolor,
                                        text: "مستقل",
                                        color4: controller.serviceType == 1
                                            ? Colors.white
                                            : AppColors.textcolor,
                                      ),
                                    ),
                                    Expanded(
                                      child: RadioTypeUser(
                                        onTap: () =>
                                            controller.selectServiceType(2),
                                        color: controller.serviceType == 2
                                            ? AppColors.secondaryColor
                                            : Colors.white,
                                        color2: controller.serviceType == 2
                                            ? AppColors.secondaryColor
                                            : Colors.grey,
                                        icon: Icons.build,
                                        color3: controller.serviceType == 2
                                            ? Colors.white
                                            : AppColors.textcolor,
                                        text: "حرفي",
                                        color4: controller.serviceType == 2
                                            ? Colors.white
                                            : AppColors.textcolor,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 20.h),
                                const TextAuth(
                                  text: "اختر تخصصك و المسمي الوظيفي",
                                  size: 16,
                                ),
                                SizedBox(height: 20.h),
                                SpecialtyDropdown(controller: controller),
                              ],
                            ],
                          );
                        },
                      ),
                      SizedBox(height: 20.h),
                      const TextAuth(text: "البريد الإلكتروني", size: 16),
                      SizedBox(height: 5.h),
                      TextFormAuth(
                        controller: controller.emailController,
                        isNum: false,
                        text: "@gmail.com",
                        suffixIcon: const Icon(
                          Icons.email_outlined,
                          color: AppColors.secondaryColor,
                        ),
                        valed: controller.validateEmail,
                        onsaved: (value) {
                          controller.emailController.text = value ?? '';
                        },
                      ),
                      SizedBox(height: 20.h),
                      const TextAuth(text: "الرقم السري", size: 16),
                      SizedBox(height: 5.h),
                      Obx(() => TextFormAuth(
                            controller: controller.passwordController,
                            isNum: false,
                            text: "",
                            obscureText: !controller.isPasswordVisible.value,
                            suffixIcon: IconButton(
                              icon: Icon(
                                controller.isPasswordVisible.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: AppColors.secondaryColor,
                              ),
                              onPressed: controller.togglePasswordVisibility,
                            ),
                            valed: controller.validatePassword,
                            onsaved: (value) {
                              controller.passwordController.text = value ?? '';
                            },
                          )),
                      SizedBox(height: 20.h),
                      const TextAuth(text: "تأكيد الرقم السري", size: 16),
                      SizedBox(height: 5.h),
                      Obx(() => TextFormAuth(
                            controller: controller.confirmPasswordController,
                            isNum: false,
                            text: "",
                            obscureText: !controller.isPasswordVisible.value,
                            suffixIcon: GestureDetector(
                              onTap: controller.togglePasswordVisibility,
                              child: Icon(
                                controller.isPasswordVisible.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: AppColors.secondaryColor,
                              ),
                            ),
                            valed: controller.validateConfirmPassword,
                            onsaved: (value) {
                              controller.confirmPasswordController.text =
                                  value ?? '';
                            },
                          )),
                      SizedBox(height: 30.h),
                      controller.statusRequest == StatusRequest.loading
                          ? const CircularProgressIndicator()
                          : ButtonAuth(
                              onPressed: controller.statusRequest ==
                                      StatusRequest.loading
                                  ? null
                                  : () {
                                      controller.signup();
                                    },
                              text: controller.statusRequest ==
                                      StatusRequest.loading
                                  ? "جاري التحميل..."
                                  : "تسجيل الحساب",
                            ),
                      SizedBox(height: 10.h),
                      const BackToLogin(),
                      SizedBox(height: 20.h),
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
