import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:waslaa/controller/Home/ProfileOWNPageController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'skill_chip.dart';
import 'package:get/get.dart';

class ProfileTab extends StatelessWidget {
  final ProfileOwnPageController controller =
      Get.put(ProfileOwnPageController());

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.0.w, vertical: 15.0.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // شريط التقدم بالخطوات
              _buildVerificationCard(controller),
              SizedBox(height: 25.h),

              // نسبة اعتماد الحساب
              _buildAccountApprovalCard(controller),
              SizedBox(height: 25.h),

              // نبذة عني
              _buildAboutMeCard(controller),
              SizedBox(height: 25.h),

              // المهارات
              _buildSkillsCard(controller),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVerificationCard(ProfileOwnPageController controller) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.0.w),
        child: Column(
          children: [
            Text(
              "ثلاث خطوات لتوثيق حسابك",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
                color: AppColors.textcolorhome,
              ),
            ),
            SizedBox(height: 20.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStepIcon("تسجيل",
                    icon: Icons.person_add,
                    isActive: controller.verification.value >= 1),
                _buildStepLine(),
                _buildStepIcon("الهاتف",
                    icon: Icons.phone,
                    isActive: controller.verification.value >= 2),
                _buildStepLine(),
                _buildStepIcon("الهوية",
                    icon: Icons.badge,
                    isActive: controller.verification.value >= 3),
                _buildStepLine(),
                _buildStepIcon("توثيق",
                    icon: Icons.verified,
                    isActive: controller.verification.value >= 3),
              ],
            ),
            SizedBox(height: 15.h),
            LinearProgressIndicator(
              value: controller.verification.value / 3.0,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
            ),
            SizedBox(height: 10.h),
            if (controller.verification.value < 3) // شرط لإظهار الزر
              Column(
                children: [
                  SizedBox(height: 10.h),
                  ElevatedButton(
                    onPressed: () {
                      Get.toNamed(
                        "/VerificationPage",
                        arguments: {
                          "identity_verification":
                              controller.identity_verification,
                          "phone_verification": controller.phone_verification,
                        },
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      padding: EdgeInsets.symmetric(
                          horizontal: 25.w, vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25.r),
                      ),
                    ),
                    child: Text(
                      'اكمال التوثيقات',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountApprovalCard(ProfileOwnPageController controller) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.0.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CircularProgressIndicator(
              value: controller.verification.value / 3.0,
              strokeWidth: 6.w,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
            ),
            SizedBox(width: 15.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text("نسبة اعتماد الحساب",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                        color: AppColors.textcolorhome)),
                SizedBox(height: 5.h),
                Text(
                  "${controller.verification.value}/3 خطوات مكتملة",
                  style: TextStyle(fontSize: 14.sp, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutMeCard(ProfileOwnPageController controller) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              "نبذة عني",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
                color: AppColors.textcolorhome,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              controller.introduction.value,
              style: TextStyle(
                color: AppColors.textcolor,
                fontSize: 14.sp,
              ),
              textAlign: TextAlign.right,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillsCard(ProfileOwnPageController controller) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(10.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              "مهاراتي",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
                color: AppColors.textcolorhome,
              ),
            ),
            SizedBox(height: 15.h),
            Wrap(
              spacing: 10.0.w,
              runSpacing: 10.0.h,
              children:
                  controller.Myskills.map((skill) => SkillChip(skill: skill))
                      .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIcon(String title,
      {required IconData icon, bool isActive = false}) {
    return Column(
      children: [
        CircleAvatar(
          radius: 18.r,
          backgroundColor: isActive ? AppColors.primaryColor : Colors.grey[300],
          child: Icon(
            icon,
            color: isActive ? Colors.white : Colors.grey,
          ),
        ),
        SizedBox(height: 5.h),
        Text(
          title,
          style: TextStyle(
            fontSize: 12.sp,
            color: isActive ? AppColors.primaryColor : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine() {
    return Expanded(
      child: Container(
        height: 3.h,
        color: Colors.grey[300],
      ),
    );
  }
}
