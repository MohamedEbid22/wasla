import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:waslaa/controller/Home/UserProfileController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/screen/Home/FreelanceProjctsDetails.dart';

class FreelanceProjcts extends StatelessWidget {
  final UserprofileController projectController =
      Get.put(UserprofileController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (projectController.projects.isEmpty) {
        return Center(
          child: Text(
            'لا توجد مشاريع',
            style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textcolorhome),
            textAlign: TextAlign.center,
          ),
        );
      }

      return ListView.builder(
        itemCount: projectController.projects.length,
        itemBuilder: (context, index) {
          var project = projectController.projects[index];
          return GestureDetector(
            onTap: () {
              Get.to(FreelanceProjctsDetails(project: project));
            },
            child: Container(
              margin: EdgeInsets.only(bottom: 15.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // صورة الغلاف
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(15.r),
                    ),
                    child: project['main_image'] != null &&
                            project['main_image'].isNotEmpty
                        ? Image.network(
                            'https://wasla.icanforsoftware.com${project['main_image']}',
                            height: 200.h,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) {
                                return child;
                              }
                              return Container(
                                height: 200.h,
                                color: Colors.grey[200],
                                child: Center(
                                  child: CircularProgressIndicator(
                                    value: loadingProgress.expectedTotalBytes !=
                                            null
                                        ? loadingProgress
                                                .cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                        : null,
                                    color:
                                        AppColors.primaryColor, // ← هنا التعديل
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 200.h,
                                color: Colors.grey[300],
                                child: Center(
                                  child: Text('حدث خطأ في تحميل الصورة'),
                                ),
                              );
                            },
                          )
                        : Container(
                            height: 200.h,
                            color: Colors.grey[300],
                            child: Center(child: Text('لا توجد صورة رئيسية')),
                          ),
                  ),

                  Padding(
                    padding: EdgeInsets.all(20.w),
                    child: Column(
                      children: [
                        // العنوان
                        Text(
                          project['title'] ?? 'عنوان المشروع',
                          style: TextStyle(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textcolorhome,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 10.h),
                        // الوصف
                        Text(
                          project['description'] ?? 'لا يوجد وصف',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColors.textcolor,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          textDirection: TextDirection.rtl,
                        ),
                        SizedBox(height: 15.h),
                        Divider(color: Colors.grey[300]),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(
                              Icons.arrow_back_ios,
                              color: AppColors.secondaryColor,
                              size: 20.sp,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                _buildInfoRow(
                                  Icons.date_range,
                                  project['date_comletion'] ?? 'غير محدد',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 12.sp,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(width: 10.w),
        Icon(
          icon,
          size: 13.sp,
          color: AppColors.secondaryColor,
        ),
      ],
    );
  }
}
