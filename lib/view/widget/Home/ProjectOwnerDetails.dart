import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_core/get_core.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:waslaa/core/constant/Colors.dart';

class ProjectOwnerDetails extends StatelessWidget {
  final Map<String, dynamic> projectData;

  const ProjectOwnerDetails({required this.projectData, Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            textDirection: TextDirection.rtl,
            // ترتيب العناصر من اليمين لليسار
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              // زيادة المسافة بين الصورة والنص
              ClipOval(
                child: CircleAvatar(
                  radius: 30.r,
                  backgroundImage: (projectData['profile_image'] != null &&
                          projectData['profile_image']!.isNotEmpty)
                      ? NetworkImage(
                          "https://wasla.icanforsoftware.com${projectData['profile_image']}")
                      : null,
                  backgroundColor: (projectData['profile_image'] == null ||
                          projectData['profile_image']!.isEmpty ||
                          projectData['profile_image'] == 'غير محدد')
                      ? AppColors.secondaryColor
                      : Colors.transparent,
                  child: (projectData['profile_image'] == null ||
                          projectData['profile_image']!.isEmpty ||
                          projectData['profile_image'] == 'غير محدد')
                      ? Icon(Icons.person, size: 30.w, color: Colors.white)
                      : null,
                ),
              ),
              SizedBox(width: 15.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      projectData['user_name'] ?? 'غير معروف',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textcolorhome,
                      ),
                    ),
                    Text(
                      textDirection:
                          TextDirection.rtl, // ترتيب العناصر من اليمين لليسار

                      projectData['specialization'] ?? 'غير محدد',
                      style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      textDirection:
                          TextDirection.rtl, // ترتيب العناصر من اليمين لليسار

                      projectData['jobTitle'] ?? 'غير محدد',
                      style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                    ),
                  ],
                ),
              ),

              IconButton(
                icon: Icon(Icons.arrow_back_ios, color: AppColors.primaryColor),
                onPressed: () {
                  Get.toNamed("/UserProfilePage",
                      arguments: projectData['user_id']);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
