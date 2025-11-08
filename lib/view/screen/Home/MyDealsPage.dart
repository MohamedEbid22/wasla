import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/MyDealsController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/widget/Home/DealCard.dart';
import 'package:waslaa/view/widget/Home/SearchBar.dart';

class MyDealPage extends StatelessWidget {
  MyDealPage({super.key});

  final MyDealsController myDealsController = Get.put(MyDealsController());
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
        title: Text(
          "مشاريعي",
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Obx(() {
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

        final filteredProjects = myDealsController.projects.where((project) {
          final title = project['title']?.toLowerCase() ?? '';
          final description = project['description']?.toLowerCase() ?? '';
          return title.contains(searchQuery.value) ||
              description.contains(searchQuery.value);
        }).toList();

        return RefreshIndicator(
          onRefresh: () async {
            await myDealsController.fetchDeals();
          },
          color: AppColors.primaryColor,
          child: filteredProjects.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 15.w, vertical: 10.h),
                      child: SearchBarWADG(
                        controller: searchController,
                        onChanged: (value) {
                          searchQuery.value = value.trim().toLowerCase();
                        },
                        text: 'ابحث عن مشاريع',
                      ),
                    ),
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 50),
                        child: Text("لا توجد مشاريع متاحة"),
                      ),
                    ),
                  ],
                )
              : ListView.builder(
                  padding: EdgeInsets.only(bottom: 10.h),
                  itemCount: filteredProjects.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 15.w, vertical: 10.h),
                        child: SearchBarWADG(
                          controller: searchController,
                          onChanged: (value) {
                            searchQuery.value = value.trim().toLowerCase();
                          },
                          text: 'ابحث عن مشاريع',
                        ),
                      );
                    }

                    final project = filteredProjects[index - 1];

                    int offers = 0;
                    var dealRequests = project['deal_requests'];
                    if (dealRequests is List) {
                      offers = dealRequests.length;
                    } else if (dealRequests is Map<String, dynamic>) {
                      offers = dealRequests.length;
                    }

                    return DealCard(
                      onTap: () {
                        Get.toNamed('/MyDealDetails', arguments: project);
                      },
                      title: project['title'] ?? 'عنوان المشروع',
                      description: project['description'] ?? 'لا يوجد وصف',
                      publisher: project['specialization'] ?? 'غير معروف',
                      date: project['date']?.toString() ?? 'غير محدد',
                      offers: offers,
                    );
                  },
                ),
        );
      }),
    );
  }
}
