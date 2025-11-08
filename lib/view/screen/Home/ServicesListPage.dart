import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/HomeController.dart';
import 'package:waslaa/core/class/ICONS.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/screen/Home/AllDealsPage.dart';
import 'package:waslaa/view/widget/Home/SearchBar.dart';

class ServicesListPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.put(HomeController());

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryColor,
        centerTitle: true,
        title: Text(
          "جميع الخدمات",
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
              controller: controller.searchController,
              onChanged: (value) {
                controller.searchQuery.value = value;
              },
              text: 'ابحث عن خدمة',
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: Obx(() {
                var filteredSpecializations = controller.specializations
                    .where((specialization) => specialization['name']
                        .toString()
                        .contains(controller.searchQuery.value))
                    .toList();

                if (filteredSpecializations.isEmpty) {
                  return Center(
                    child: Text(
                      'لا يوجد نتائج',
                      style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: filteredSpecializations.length,
                  itemBuilder: (context, index) {
                    return _buildServiceCard(
                        context, filteredSpecializations[index]);
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(BuildContext context, Map<String, dynamic> service) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.r),
      ),
      margin: EdgeInsets.symmetric(vertical: 10.h),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 15.w),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(
              freelancerIcons[service['icon']] ?? freelancerIcons['default']!,
              size: 28.sp,
            ),
            Text(
              textAlign: TextAlign.right,
              service['name'].toString(),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textcolorhome,
              ),
            ),
          ],
        ),
        onTap: () {
          Get.to(() => AllDealsPage(
                serviceTitle: service['name'].toString(),
                specializationId: service['id'],
              ));
        },
      ),
    );
  }
}
