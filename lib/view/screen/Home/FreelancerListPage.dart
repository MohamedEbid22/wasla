import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/FreelancerListController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/widget/Home/SearchBar.dart';

class FreelancerListPage extends StatelessWidget {
  final FreelancerListController controller =
      Get.put(FreelancerListController());

  @override
  Widget build(BuildContext context) {
    TextEditingController searchController = TextEditingController();
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryColor,
        centerTitle: true,
        title: Text(
          "جميع المستقلين",
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
            child: SearchBarWADG(
              controller: searchController,
              onChanged: (value) {
                controller.searchQuery.value = value;
              },
              text: 'ابحث عن مستقلين',
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: Obx(() {
                if (controller.isLoading.value) {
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

                List<Map<String, dynamic>> filteredFreelancers =
                    controller.freelancers.where((freelancer) {
                  return freelancer['name']
                      .toString()
                      .contains(controller.searchQuery.value);
                }).toList();

                if (filteredFreelancers.isEmpty) {
                  return Center(
                    child: Text(
                      'لا يوجد نتائج',
                      style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: filteredFreelancers.length,
                  itemBuilder: (context, index) {
                    return _buildFreelancerCard(filteredFreelancers[index]);
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFreelancerCard(Map<String, dynamic> freelancer) {
    return InkWell(
      onTap: () {
        Get.toNamed("/UserProfilePage", arguments: freelancer['id']);
      },
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.r),
        ),
        color: const Color.fromARGB(255, 236, 236, 236),
        margin: EdgeInsets.symmetric(vertical: 10.h),
        child: Padding(
          padding: EdgeInsets.all(10.w),
          child: Row(
            children: [
              // أيقونة الانتقال إلى صفحة المستخدم
              IconButton(
                icon: Icon(Icons.arrow_back_ios_new_outlined,
                    color: AppColors.secondaryColor),
                onPressed: () {
                  Get.toNamed("/UserProfilePage", arguments: freelancer['id']);
                },
              ),
              // عمود يحتوي على بيانات المستقل
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // الاسم
                    Text(
                      freelancer['name']!,
                      style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textcolorhome),
                    ),
                    // المسمى الوظيفي
                    Text(
                      freelancer['specialization'] ?? " ",
                      style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 5.h),
                    // التقييم
                    // وصف المستقل
                    Text(
                      freelancer['jobTitle'] ?? " ",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                      textAlign: TextAlign.right,
                    ),
                    SizedBox(height: 5.h),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // توليد النجوم بناءً على البيانات القادمة من API
                        Row(
                          children: [
                            for (int i = 0; i < (freelancer['full'] ?? 0); i++)
                              Icon(Icons.star,
                                  color: Colors.amber, size: 14.sp),
                            for (int i = 0; i < (freelancer['half'] ?? 0); i++)
                              Icon(Icons.star_half,
                                  color: Colors.amber, size: 14.sp),
                            for (int i = 0; i < (freelancer['empty'] ?? 0); i++)
                              Icon(Icons.star_border,
                                  color: Colors.grey, size: 14.sp),
                          ],
                        ),
                      ],
                    ),

                    SizedBox(height: 10.h),
                    Text(
                      "عدد المشاريع: ${freelancer['projectsCount'] ?? 0}",
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 10.w),

              // صورة دائرية على اليسار
              ClipOval(
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 35.r,
                    backgroundImage: (freelancer['image'] != null &&
                            freelancer['image']!.isNotEmpty)
                        ? NetworkImage(
                            "https://wasla.icanforsoftware.com${freelancer['image']}")
                        : null,
                    backgroundColor: (freelancer['image'] == null ||
                            freelancer['image']!.isEmpty)
                        ? AppColors.secondaryColor
                        : Colors.transparent,
                    child: (freelancer['image'] == null ||
                            freelancer['image']!.isEmpty)
                        ? Icon(Icons.person, size: 30.w, color: Colors.white)
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
