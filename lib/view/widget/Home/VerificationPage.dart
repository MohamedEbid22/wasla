import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/VerificationController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:lucide_icons/lucide_icons.dart';

class VerificationPage extends StatelessWidget {
  final VerificationController controller = Get.put(VerificationController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "توثيق الحساب",
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.primaryColor,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildInstructions(),
            SizedBox(height: 20.h),
            _buildVerificationStatus(
                "توثيق رقم الهاتف",
                controller.phone_verification,
                _buildPhoneVerificationCard(),
                LucideIcons.phone,
                1),
            SizedBox(height: 20.h),
            _buildVerificationStatus(
                "توثيق الهوية",
                controller.identity_verification,
                _buildIDVerificationCard(),
                LucideIcons.userCheck,
                2),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationStatus(
      String title, RxInt status, Widget card, IconData icon, int vald) {
    return Obx(() {
      switch (status.value) {
        case 1:
          return _buildCard(
            title: title,
            icon: LucideIcons.userCheck,
            child: Column(
              children: [
                SizedBox(height: 10.h),
                _buildStatusCard("تم التوثيق بنجاح", icon,
                    const Color.fromARGB(255, 103, 103, 103))
              ],
            ),
          );
        case 2:
          return _buildCard(
            title: title,
            icon: icon,
            child: Column(
              children: [
                if (vald == 1)
                  Column(
                    children: [
                      SizedBox(height: 10.h),
                      Text("رقم الهاتف: ${controller.phoneNumber.value}",
                          style: TextStyle(
                              fontSize: 16.sp, color: Colors.grey[700])),
                      SizedBox(height: 10.h),
                      Text("كود التوثيق: ${controller.verificationCode.value}",
                          style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryColor)),
                    ],
                  ),
                SizedBox(height: 10.h),
                _buildStatusCard(
                    "جاري التحقق من البيانات سيتم مراجعتها خلال 24 ساعه وستتلقي اشعار",
                    Icons.hourglass_bottom,
                    const Color.fromARGB(255, 103, 103, 103))
              ],
            ),
          );
        default:
          return card;
      }
    });
  }

  Widget _buildStatusCard(String text, IconData icon, Color color) {
    return Padding(
      padding: EdgeInsets.all(16.0),
      child: Text(text,
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 14.sp, fontWeight: FontWeight.bold, color: color)),
    );
  }

  Widget _buildPhoneVerificationCard() {
    return _buildCard(
      title: "توثيق رقم الهاتف",
      icon: LucideIcons.phone,
      child: Column(
        children: [
          Obx(() {
            return controller.isCodeVisible.value
                ? Text(
                    "رقم الهاتف: ${controller.phoneNumber.value}",
                    style: TextStyle(fontSize: 16.sp, color: Colors.grey[700]),
                  )
                : Container();
          }),
          SizedBox(height: 10.h),
          Obx(() {
            return controller.isCodeVisible.value
                ? Text(
                    "كود التوثيق: ${controller.verificationCode.value}",
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryColor,
                    ),
                  )
                : Container(); // لا تظهر أي شيء إذا لم يتم الضغط على الزر
          }),
          SizedBox(height: 15.h),
          Obx(() => _buildLoadingButton(
                "الحصول على كود التوثيق",
                controller.isButtonEnabled,
                controller.isLoading,
                controller.fetchVerificationData,
              )),
        ],
      ),
    );
  }

  Widget _buildIDVerificationCard() {
    return _buildCard(
      title: "توثيق الهوية",
      icon: LucideIcons.userCheck,
      child: Column(
        children: [
          SizedBox(height: 10.h),
          Obx(() => _buildImagePicker("التقاط صورة شخصية",
              controller.pickProfileImage, controller.profileImage)),
          SizedBox(height: 10.h),
          Obx(() => _buildImagePicker("رفع صورة البطاقة - الوجه",
              controller.pickFrontIDImage, controller.frontIDImage)),
          SizedBox(height: 10.h),
          Obx(() => _buildImagePicker("رفع صورة البطاقة - الظهر",
              controller.pickBackIDImage, controller.backIDImage)),
          SizedBox(height: 20.h),
          Obx(() => _buildLoadingButton(
                "إرسال طلب التوثيق",
                RxBool(controller.phone_verification.value == 1 ||
                    controller.phone_verification.value == 2),
                controller.isLoading,
                controller.uploadIdentityVerification,
              )),
        ],
      ),
    );
  }

  Widget _buildImagePicker(String text, VoidCallback onPick, Rx<File?> image) {
    return image.value == null
        ? _buildButton(text, onPick)
        : Image.file(image.value!, height: 100.h);
  }

  Widget _buildCard(
      {required String title, required IconData icon, required Widget child}) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      child: Padding(
        padding: EdgeInsets.all(16.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: AppColors.primaryColor, size: 24.sp),
                SizedBox(width: 8.w),
                Text(title,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.sp,
                        color: AppColors.textcolorhome)),
              ],
            ),
            SizedBox(height: 10.h),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildButton(String text, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity, // جعل الزر بعرض الشاشة
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25.r), // زوايا أكثر استدارة
          ),
          padding:
              EdgeInsets.symmetric(vertical: 14.h), // تحسين المساحة الداخلية
          elevation: 5, // إضافة ظل ناعم
          shadowColor:
              AppColors.secondaryColor.withOpacity(0.3), // تأثير ظل خفيف
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.2, // تحسين وضوح النص
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingButton(String text, RxBool isEnabled, RxBool isLoading,
      Future<void> Function() onPressed) {
    return SizedBox(
      width: double.infinity, // جعل الزر بعرض الشاشة
      child: ElevatedButton(
        onPressed: isEnabled.value ? () async => await onPressed() : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isEnabled.value
              ? AppColors.secondaryColor
              : Colors.grey[400], // زر غير نشط عند التعطيل
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25.r), // زوايا أكثر نعومة
          ),
          padding: EdgeInsets.symmetric(vertical: 14.h), // تحسين الحجم
          elevation: isEnabled.value ? 6 : 0, // إضافة ظل ناعم عند التفعيل فقط
          shadowColor: AppColors.secondaryColor.withOpacity(0.3), // تأثير ظل
        ),
        child: isLoading.value
            ? SizedBox(
                width: 24.w,
                height: 24.w,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                text,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}

Widget _buildInstructions() {
  return Directionality(
    textDirection: TextDirection.rtl,
    child: Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "تعليمات التوثيق",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
                color: AppColors.textcolorhome,
              ),
            ),
            SizedBox(height: 10.h),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: "1 - ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  TextSpan(
                    text: "قم بالضغط على زر \"الحصول على كود التوثيق\"\n",
                    style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
                  ),
                  TextSpan(
                    text: "2 - ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  TextSpan(
                    text:
                        "سيظهر لك كود التوثيق ورقم هاتف يجب إرسال الكود إليه عبر رسالة SMS\n",
                    style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
                  ),
                  TextSpan(
                    text: "3 - ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  TextSpan(
                    text:
                        "بعد إرسال الرسالة سيتم مراجعة الكود خلال 24 ساعة وبعدها سيتم إشعارك بنتيجة التحقق\n",
                    style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
                  ),
                  TextSpan(
                    text: "4 - ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  TextSpan(
                    text:
                        "لرفع صورة الهوية تأكد من التقاط صورة واضحة لوجه البطاقة الأمامي والخلفي\n",
                    style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
                  ),
                  TextSpan(
                    text: "5 - ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  TextSpan(
                    text:
                        "قم بالتقاط صورة شخصية حديثة لك مع التأكد من أن وجهك واضح\n",
                    style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
                  ),
                  TextSpan(
                    text: "6 - ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  TextSpan(
                    text:
                        "اضغط على زر \"إرسال طلب التوثيق\" بعد رفع جميع الصور المطلوبة\n",
                    style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
                  ),
                  TextSpan(
                    text: "7 - ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  TextSpan(
                    text:
                        "سيتم مراجعة جميع المستندات خلال 24 ساعة وستتلقى إشعارًا بالحالة\n",
                    style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
                  ),
                ],
              ),
              textAlign: TextAlign.right,
              style: TextStyle(height: 2), // زيادة المسافة بين السطور
            ),
          ],
        ),
      ),
    ),
  );
}
