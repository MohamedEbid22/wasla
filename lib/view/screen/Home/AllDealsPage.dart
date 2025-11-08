import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/AllDealsController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/widget/Home/DealCard.dart';
import 'package:waslaa/view/widget/Home/SearchBar.dart';

class AllDealsPage extends StatelessWidget {
  final String serviceTitle;
  final int specializationId;

  const AllDealsPage(
      {required this.serviceTitle, Key? key, required this.specializationId})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    AllDealsController controller = Get.put(AllDealsController());
    TextEditingController searchController = TextEditingController();
    RxString searchQuery = ''.obs;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchProjects(specializationId: specializationId);
    });

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
        title: Text(
          serviceTitle.isEmpty ? "المشاريع" : serviceTitle,
          style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await controller.fetchProjects(specializationId: specializationId);
        },
        color: AppColors.primaryColor,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
              child: SearchBarWADG(
                controller: searchController,
                onChanged: (value) {
                  searchQuery.value = value;
                },
                text: 'ابحث عن مشاريع',
              ),
            ),
            Expanded(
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

                List projects = controller.projects.where((project) {
                  return project['title']!.contains(searchQuery.value);
                }).toList();

                if (projects.isEmpty) {
                  return Center(
                    child: Text(
                      'لا يوجد نتائج',
                      style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: projects.length,
                  itemBuilder: (context, index) {
                    var project = projects[index];
                    return DealCard(
                      onTap: () {
                        Get.toNamed("/AllDelasDetailsPage", arguments: project);
                      },
                      title: project['title'] ?? 'عنوان المشروع',
                      description: project['description'] ?? 'لا يوجد وصف',
                      publisher: project['publisher'] ?? 'غير معروف',
                      date: project['date'] ?? 'غير محدد',
                      offers: project['offers'],
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
