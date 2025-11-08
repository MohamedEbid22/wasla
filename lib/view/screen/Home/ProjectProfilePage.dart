import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:waslaa/controller/Home/MyDealsController.dart';
import 'package:waslaa/controller/Home/ProfileOWNPageController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/screen/Home/ProjectProfileDetailsPage.dart';
import 'package:waslaa/view/widget/Home/DealCard.dart';

class PorProject extends StatelessWidget {
  final ProfileOwnPageController projectController =
      Get.put(ProfileOwnPageController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (projectController.typeuser.value == 2) {
        // للمستقلين أو الحرفيين عرض كلا من PorProject و MyDealPage معاً
        return Column(
          children: [
            // أولاً: PorProject
            Expanded(
              child: PorProject(),
            ),
            // ثانياً: MyDealPage
          ],
        );
      } else if (projectController.typeuser.value == 1) {
        // عرض MyDealPage فقط للعملاء
        return MyDealPage();
      } else {
        // في حال كان نوع المستخدم غير معروف
        return Center(child: Text("نوع المستخدم غير محدد"));
      }
    });
  }
}

// PorProject
class porProject extends StatelessWidget {
  final ProfileOwnPageController projectController =
      Get.put(ProfileOwnPageController());

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // محتوى الصفحة
        Obx(() {
          if (projectController.projects.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'لا توجد مشاريع متاحة',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.sp,
                        color: AppColors.textcolorhome),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20.h),
                  ElevatedButton(
                    onPressed: () {
                      // الانتقال إلى صفحة رفع مشروع جديد
                      Get.toNamed('/UploadProjectPage');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondaryColor,
                      padding: EdgeInsets.symmetric(
                          horizontal: 20.w, vertical: 10.h),
                    ),
                    child: Text(
                      'إضافة مشروع جديد',
                      style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: projectController.projects.length,
            itemBuilder: (context, index) {
              var project = projectController.projects[index];
              return GestureDetector(
                onTap: () {
                  Get.to(ProjectProfileDetailsPage(project: project));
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
                        child: project['main i_mage'] != null &&
                                project['main i_mage'].isNotEmpty
                            ? Image.network(
                                'https://wasla.icanforsoftware.com${project['main i_mage']}',
                                height: 200.h,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                height: 200.h,
                                color: Colors.grey[300],
                                child:
                                    Center(child: Text('لا توجد صورة رئيسية')),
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
        }),
        // زر إضافة مشروع جديد
        Positioned(
          bottom: 20.h,
          right: 20.w,
          child: FloatingActionButton(
            onPressed: () {
              // الانتقال إلى صفحة رفع مشروع جديد
              Get.toNamed('/UploadProjectPage');
            },
            child: Icon(
              Icons.add,
              color: Colors.white,
            ),
            backgroundColor: AppColors.secondaryColor,
          ),
        ),
      ],
    );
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

// MyDealPage
class MyDealPage extends StatelessWidget {
  MyDealPage({super.key});

  final MyDealsController myDealsController = Get.put(MyDealsController());
  final RxString searchQuery = ''.obs;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Obx(() {
            if (myDealsController.isLoading.value) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SpinKitFadingCircle(
                      color: AppColors.primaryColor,
                      size: 50.sp,
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              );
            }

            final filteredProjects =
                myDealsController.projects.where((project) {
              final title = project['title']?.toLowerCase() ?? '';
              final description = project['description']?.toLowerCase() ?? '';
              return title.contains(searchQuery.value) ||
                  description.contains(searchQuery.value);
            }).toList();

            if (filteredProjects.isEmpty) {
              return const Center(
                child: Text("لا توجد مشاريع متاحة"),
              );
            }

            return ListView.builder(
              itemCount: filteredProjects.length,
              itemBuilder: (context, index) {
                final project = filteredProjects[index];
                return DealCard(
                  onTap: () {
                    Get.toNamed('/MyDealDetails', arguments: project);
                  },
                  title: project['title'] ?? 'عنوان المشروع',
                  description: project['description'] ?? 'لا يوجد وصف',
                  publisher: project['specialization'] ?? 'غير معروف',
                  date: project['date']?.toString() ?? 'غير محدد',
                  offers: project['deal_requests'] is Map
                      ? (project['deal_requests'] as Map).values.length
                      : 0,
                );
              },
            );
          }),
        ),
      ],
    );
  }
}
