import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/HomeController.dart';
import 'package:waslaa/controller/Home/NotificationsController.dart';
import 'package:waslaa/core/class/ICONS.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/screen/Home/AllDealsPage.dart';
import 'package:waslaa/view/widget/Home/AppBerHome.dart';
import 'package:waslaa/view/widget/Home/Curve.dart';
import 'package:waslaa/view/widget/Home/DrawerHome.dart';
import 'package:waslaa/view/widget/Home/SearchBar.dart';
import 'package:waslaa/view/widget/Home/ServiceTile.dart';
import 'package:waslaa/view/widget/Home/FreelancerCard.dart';
import 'package:waslaa/view/widget/Home/ShowMore.dart';

class HomePage extends StatelessWidget {
  final VoidCallback onPersonIconPressed;

  const HomePage({required this.onPersonIconPressed, super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.put(HomeController());
    final NotificationsController notificationcontroller =
        Get.put(NotificationsController());

    return Scaffold(
      appBar: AppBarHome(
        onPressedIconPerson: onPersonIconPressed,
        onPressedIconNotifications: () {
          Get.toNamed("/NotificationsPage");
          notificationcontroller.markAsRead();
        },
      ),
      endDrawer: DrawerHome(),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: AppColors.primaryColor,
        child: SingleChildScrollView(
          child: Column(
            children: [
              const CurveHome(),
              Padding(
                padding:
                    EdgeInsets.symmetric(horizontal: 5.0.w, vertical: 15.h),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: SearchBarWADG(
                        controller: controller.searchController,
                        onChanged: (value) {
                          controller.updateSearchQuery(value);
                        },
                        text: 'ابحث عن خدمة',
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Obx(() {
                      if (controller.typeuser == 0 ||
                          controller.typeuser == 1) {
                        return Center(
                          child: ElevatedButton(
                            onPressed: () {
                              print(controller.userType);
                              Get.toNamed("/AddDealPage");
                            },
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 60.w, vertical: 12.h),
                              backgroundColor: AppColors.primaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25.r),
                              ),
                            ),
                            child: Text(
                              'ابدأ مشروعك الآن',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      }
                      return Container();
                    }),
                    SizedBox(height: 25.h),
                    Text(
                      'فئات الخدمات',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textcolorhome,
                      ),
                    ),
                    SizedBox(height: 40.h),
                    Obx(() {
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

                      var filteredSpecializations = controller.specializations
                          .where((specialization) => specialization['name']
                              .toString()
                              .contains(controller.searchQuery.value))
                          .toList();
                      if (filteredSpecializations.isEmpty) {
                        return Center(
                          child: Column(
                            children: [
                              SizedBox(height: 20.h),
                              Text(
                                'لا يوجد نتائج',
                                style: TextStyle(
                                    fontSize: 16.sp, color: Colors.grey),
                              ),
                              SizedBox(height: 50.h),
                            ],
                          ),
                        );
                      }

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                        ),
                        itemCount: filteredSpecializations.length > 6
                            ? 6
                            : filteredSpecializations.length,
                        itemBuilder: (context, index) {
                          return _buildServiceTile(
                            freelancerIcons[filteredSpecializations[index]
                                    ['icon']] ??
                                freelancerIcons['default']!,
                            filteredSpecializations[index]['name'] as String,
                            () {
                              Get.to(() => AllDealsPage(
                                  serviceTitle: filteredSpecializations[index]
                                          ['name']
                                      .toString(),
                                  specializationId:
                                      filteredSpecializations[index]['id']));
                            },
                          );
                        },
                      );
                    }),
                    Showmore(
                      onTap: () {
                        Get.toNamed("/ServicesListPage");
                      },
                      text: 'عرض المزيد',
                    ),
                    SizedBox(height: 30.h),
                    SizedBox(height: 40.h),
                    Text(
                      'أفضل المستقلين',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textcolorhome,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Obx(() {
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

                      if (controller.bestFreelancers.isEmpty) {
                        return Center(
                          child: Column(
                            children: [
                              SizedBox(height: 20.h),
                              Text(
                                'لا يوجد مستقلين',
                                style: TextStyle(
                                    fontSize: 16.sp, color: Colors.grey),
                              ),
                              SizedBox(height: 50.h),
                            ],
                          ),
                        );
                      }

                      return Container(
                        height: 0.25.sh,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: controller.bestFreelancers.length,
                          itemBuilder: (context, index) {
                            var freelancer = controller.bestFreelancers[index];
                            return FreelancerCard(
                              name: freelancer['name'],
                              profileImage: freelancer['profile_image'] ?? '',
                              rating: freelancer['range'],
                              onTap: () {
                                Get.toNamed("/UserProfilePage",
                                    arguments: freelancer['id']);
                              },
                              completedProjects: 4,
                            );
                          },
                        ),
                      );
                    }),
                    SizedBox(height: 30.h),
                    Showmore(
                      onTap: () {
                        Get.toNamed("/FreelancerListPage");
                      },
                      text: 'عرض المزيد',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _refreshData() async {
    Get.put(NotificationsController());
    final HomeController controller = Get.find<HomeController>();
    await controller.fetchSpecializations();
    await controller.fetchBestFreelancers();
  }

  Widget _buildServiceTile(IconData icon, String title, VoidCallback onTap) {
    return ServiceTile(icon: icon, title: title, onTap: onTap);
  }
}
