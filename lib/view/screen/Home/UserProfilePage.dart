import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/UserProfileController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/screen/Home/FreelanceProjcts.dart';
import 'package:waslaa/view/widget/Home/UserProfile_Info.dart';

class UserProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    UserprofileController controller = Get.put(UserprofileController());
    return DefaultTabController(
        length: 2, // عدد التابات
        initialIndex: 1, // يبدأ من التبويب الثاني (الملف الشخصي)
        child: Scaffold(
            appBar: AppBar(
              elevation: 0,
              backgroundColor: AppColors.primaryColor,
              centerTitle: true,
              title: Text(
                "الملف الشخصي",
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              iconTheme: IconThemeData(color: Colors.white),
            ),
            body: Obx(() {
              return controller.isLoading.value
                  ? Center(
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
                    ) // عرض مؤشر التحميل
                  : _buildProfileView(); // عرض الملف الشخصي بعد التحميل
            })));
  }

  Widget _buildProfileView() {
    return DefaultTabController(
      length: 2,
      initialIndex: 1, // اجعل علامة التبويب الافتراضية "الملف الشخصي"
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            SizedBox(height: 50.h),
            _buildUserInfo(),
            SizedBox(height: 10.h),
            _buildTabBar(),
            SizedBox(height: 5.h),
            _buildTabBarView(),
          ],
        ),
      ),
    );
  }
  // Other widgets such as _buildHeader, _buildUserInfo, _buildEditButton, etc.
}

Widget _buildHeader() {
  UserprofileController controller = Get.put(UserprofileController());

  return Obx(() {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              height: 80.h,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppColors.primaryColor,
                    AppColors.secondaryColor,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30.r),
                  bottomRight: Radius.circular(30.r),
                ),
              ),
            ),
            Positioned(
              bottom: -40.h,
              child: GestureDetector(
                onTap: () {
                  if (controller.profileImage.value.isNotEmpty) {
                    _showFullImageDialog(controller.profileImage.value);
                  }
                },
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 60.r,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 55.r,
                        backgroundImage: (controller
                                .profileImage.value.isNotEmpty)
                            ? NetworkImage(
                                "https://wasla.icanforsoftware.com${controller.profileImage.value}")
                            : null,
                        backgroundColor: (controller.profileImage.value.isEmpty)
                            ? AppColors.secondaryColor
                            : Colors.transparent,
                        child: (controller.profileImage.value.isEmpty)
                            ? Icon(Icons.person,
                                size: 30.w, color: Colors.white)
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  });
}

// دالة لعرض الصورة بالحجم الكامل في نافذة منبثقة
void _showFullImageDialog(String imageUrl) {
  Get.dialog(
    Dialog(
      backgroundColor: Colors.transparent,
      child: InteractiveViewer(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10.r),
          child: Image.network(
            "https://wasla.icanforsoftware.com$imageUrl",
            fit: BoxFit.contain,
          ),
        ),
      ),
    ),
  );
}

Widget _buildUserInfo() {
  UserprofileController controller = Get.put(UserprofileController());

  return Column(
    children: [
      Text(controller.userName.value,
          style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textcolorhome)),
      Text(controller.typeuserjop.value,
          style: TextStyle(color: AppColors.textcolor, fontSize: 16.sp)),
      Text(controller.specialization.value,
          style: TextStyle(color: AppColors.textcolor, fontSize: 16.sp)),
      SizedBox(height: 5.h),
      _buildLocationAndRating(),
    ],
  );
}

Widget _buildLocationAndRating() {
  UserprofileController controller = Get.put(UserprofileController());

  return Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      // الموقع الجغرافي
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.location_on, color: AppColors.secondaryColor, size: 22.sp),
          SizedBox(width: 5.w),
          Text(
            "${controller.city.value}  ${controller.country.value}",
            style: TextStyle(
              color: AppColors.textcolor,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),

      SizedBox(height: 10.h),

      // تصميم التقييم داخل Card ليبدو احترافيًا
      Card(
        elevation: 2, // تقليل الارتفاع لتقليل الحجم العام
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20), // تقليل الحواف ليصبح أصغر
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: 8.w, vertical: 5.h), // تصغير الـ padding
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // النجوم بحجم أصغر
              Row(
                children: [
                  for (int i = 0; i < controller.fullStars.value; i++)
                    Icon(Icons.star,
                        color: Colors.amber, size: 18.sp), // تصغير الأيقونات
                  for (int i = 0; i < controller.halfStars.value; i++)
                    Icon(Icons.star_half, color: Colors.amber, size: 18.sp),
                  for (int i = 0; i < controller.emptyStars.value; i++)
                    Icon(Icons.star_border, color: Colors.grey, size: 18.sp),
                ],
              ),

              SizedBox(width: 6.w), // تقليل المسافة بين النجوم والتقييم

              // التقييم الرقمي داخل كونتينر أصغر
              Container(
                padding: EdgeInsets.symmetric(
                    horizontal: 8.w, vertical: 3.h), // تقليل حجم الكونتينر
                decoration: BoxDecoration(
                  color: const Color.fromARGB(238, 255, 134, 34),
                  borderRadius: BorderRadius.circular(12), // تصغير الحواف أكثر
                ),
                child: Text(
                  controller.ratingAverage.value,
                  style: TextStyle(
                    color: const Color.fromARGB(
                        221, 255, 255, 255), // جعل اللون أوضح بدل الرمادي
                    fontSize: 12.sp, // تصغير النص قليلاً
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      )
    ],
  );
}

Widget _buildTabBar() {
  return const TabBar(
    indicatorColor: AppColors.secondaryColor,
    labelColor: AppColors.primaryColor,
    unselectedLabelColor: AppColors.textcolor,
    tabs: [
      Tab(text: "معرض الأعمال"),
      Tab(text: "الملف الشخصي"),
    ],
  );
}

Widget _buildTabBarView() {
  return SizedBox(
    height: 400.h, // Adjust height as needed
    child: TabBarView(
      children: [
        FreelanceProjcts(),
        UserProfile_Info(),
      ],
    ),
  );
}
