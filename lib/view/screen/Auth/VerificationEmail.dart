import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Auth/verificationEmailController.dart';
import 'package:waslaa/core/class/handlingdataview.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/widget/Auth/Button_Auth.dart';

class VerificationEmail extends StatelessWidget {
  const VerificationEmail({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(VerificationEmailController());

    return Scaffold(
      backgroundColor: Color(0xFFF7F9FC), // لون خلفية فاتح
      body: GetBuilder<VerificationEmailController>(
        builder: (controller) {
          // Show success screen if verification is successful
          if (controller.status == 1) {
            return _buildSuccessScreen();
          }
          // Main verification screen
          return Obx(() => HandlingDataView(
              statusRequest: controller.statusRequest.value,
              widget: _buildVerificationForm(controller, context)));
        },
      ),
    );
  }

  Widget _buildSuccessScreen() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 20.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: 5.h),
            Stack(
              alignment: Alignment.center,
              children: [
                _buildCircle(170, Color.fromARGB(202, 223, 223, 223)),
                _buildCircle(155, AppColors.primaryColor),
                _buildCircle(140, Color.fromARGB(253, 84, 214, 168)),
                Icon(
                  Icons.check,
                  size: 50.sp,
                  color: Colors.white,
                ),
              ],
            ),
            SizedBox(height: 20.h),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 5.w),
              child: Text(
                "تم التحقق من البريد الإلكتروني بنجاح",
                style: TextStyle(
                  fontSize: 20.sp,
                  color: AppColors.textcolorhome,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 40.h),
            ButtonAuth(
              onPressed: () {
                Get.offAllNamed('/LoginScreen');
              },
              text: "تسجيل الدخول",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationForm(
      VerificationEmailController controller, BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20.0.r),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildVerificationInstructions(),
          SizedBox(height: 30.h),
          _buildCodeInputField(controller, context),
          SizedBox(height: 30.h),
          _buildCountdownOrRequestNewCode(controller),
          SizedBox(height: 20.h),
          ButtonAuth(
            onPressed: controller.verifyCode,
            text: "تحقق",
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationInstructions() {
    return Column(
      children: [
        Text(
          "أدخل رمز التحقق المكون من 7 أرقام المرسل إليك",
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textcolorhome,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 20.h),
        GetBuilder<VerificationEmailController>(
          builder: (controller) => Text(
            controller.user_email, // عرض البريد الإلكتروني المخزن
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.secondaryColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCodeInputField(
      VerificationEmailController controller, BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        return SizedBox(
          width: 40.w,
          child: TextFormField(
            focusNode: controller.focusNodes[index],
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 1,
            style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textcolor),
            decoration: InputDecoration(
              counterText: "",
              fillColor: Colors.white,
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.r),
                borderSide:
                    BorderSide(color: AppColors.primaryColor, width: 2.w),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.r),
                borderSide:
                    BorderSide(color: AppColors.primaryColor, width: 2.w),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.r),
                borderSide: BorderSide(
                    color: AppColors.primaryColor.withOpacity(0.6), width: 2.w),
              ),
            ),
            onChanged: (value) {
              controller.onCodeChanged(value, index);
              if (value.isNotEmpty && index < 6) {
                FocusScope.of(context)
                    .requestFocus(controller.focusNodes[index + 1]);
              }
            },
          ),
        );
      }),
    );
  }

  Widget _buildCountdownOrRequestNewCode(
      VerificationEmailController controller) {
    if (!controller.canRequestNewCode) {
      return Padding(
        padding: EdgeInsets.only(top: 20.h),
        child: Text(
          "يمكنك طلب رمز جديد بعد: ${controller.remainingTime ~/ 60}:${(controller.remainingTime % 60).toString().padLeft(2, '0')}",
          style: TextStyle(
            fontSize: 15.sp,
            color: Color.fromARGB(255, 153, 153, 153),
          ),
        ),
      );
    } else {
      return Padding(
        padding: EdgeInsets.only(top: 20.h),
        child: TextButton(
          onPressed: controller.requestNewCode,
          child: Text(
            "طلب رمز جديد",
            style: TextStyle(
              color: AppColors.primaryColor,
              fontSize: 17.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }
  }

  Widget _buildCircle(double diameter, Color color) {
    return Container(
      width: diameter.w,
      height: diameter.h,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
