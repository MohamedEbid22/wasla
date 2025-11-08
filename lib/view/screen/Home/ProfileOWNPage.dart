import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/ProfileOWNPageController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/screen/Home/ProjectProfilePage.dart';
import 'package:waslaa/view/widget/Home/Profile_Info.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileGuestPage extends StatelessWidget {
  const ProfileGuestPage({super.key});

  @override
  Widget build(BuildContext context) {
    ProfileOwnPageController controller = Get.put(ProfileOwnPageController());
    Future<void> _refreshData() async {
      final ProfileOwnPageController controller =
          Get.find<ProfileOwnPageController>();
      await controller.getUserData();
    }

    return Scaffold(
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
          leading: Obx(() {
            if (controller.typeuser.value == 1 ||
                controller.typeuser.value == 2) {
              return IconButton(
                icon: Icon(Icons.edit, color: Colors.white),
                onPressed: () {
                  Get.toNamed("/EditProfilePage");
                },
              );
            }
            return Container();
          }),
          actions: [
            Obx(() {
              if (controller.typeuser.value == 1 ||
                  controller.typeuser.value == 2) {
                return IconButton(
                  icon: Icon(Icons.add_circle_outline_outlined),
                  onPressed: () {
                    _showAddContractorDialog(context);
                  },
                );
              }
              return Container();
            }),
            Obx(() {
              if (controller.typeuser.value == 1 ||
                  controller.typeuser.value == 2) {
                return IconButton(
                  icon: Icon(Icons.exit_to_app),
                  onPressed: () {
                    _showLogoutDialog(context);
                  },
                );
              }
              return Container();
            }),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _refreshData,
          color: AppColors.primaryColor,
          child: Obx(
            () => controller.typeuser.value == 0
                ? _buildGuestView() // Show guest view if typeuser is 0 (guest)
                : _buildProfileView(), // Show profile view if typeuser is not guest
          ),
        ));
  }

  Widget _buildGuestView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.account_circle_rounded, size: 80.r, color: Colors.grey),
          SizedBox(height: 20.h),
          Text(
            'لا توجد معلومات حساب',
            style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textcolorhome),
          ),
          SizedBox(height: 10.h),
          Text(
            'يجب عليك تسجيل الدخول لإنشاء حساب أو تعديل معلوماتك الشخصية',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 16.sp,
                color: AppColors.textcolorhome.withOpacity(0.7)),
          ),
          SizedBox(height: 30.h),
          ElevatedButton(
            onPressed: () {
              Get.toNamed("/LoginScreen");
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondaryColor,
              padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 12.h),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25.r)),
            ),
            child: Text('تسجيل الدخول',
                style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
          ),
        ],
      ),
    );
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
  final controller = Get.put(ProfileOwnPageController());

  return Obx(() {
    return SizedBox(
      height: 125.h,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          // خلفية الهيدر
          Container(
            height: 100.h,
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
                bottomLeft: Radius.circular(35.r),
                bottomRight: Radius.circular(35.r),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
          ),

          // صورة البروفايل + أيقونة الكاميرا
          Positioned(
            top: 30.h,
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                // إطار أبيض حول الصورة
                Container(
                  padding: EdgeInsets.all(4.w),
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
                    radius: 55.r,
                    backgroundImage: (controller.profileImage.value.isNotEmpty)
                        ? NetworkImage(
                            "https://wasla.icanforsoftware.com${controller.profileImage.value}")
                        : null,
                    backgroundColor: (controller.profileImage.value.isEmpty)
                        ? AppColors.secondaryColor
                        : Colors.transparent,
                    child: (controller.profileImage.value.isEmpty)
                        ? Icon(Icons.person, size: 30.w, color: Colors.white)
                        : null,
                  ),
                ),

                // أيقونة الكاميرا
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () async {
                      await controller.pickImage();
                    },
                    child: Container(
                      width: 32.w,
                      height: 32.w,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.camera_alt,
                        color: AppColors.primaryColor,
                        size: 18.sp,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  });
}

Widget _buildUserInfo() {
  final ProfileOwnPageController controller =
      Get.put(ProfileOwnPageController());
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
  ProfileOwnPageController controller = Get.put(ProfileOwnPageController());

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
            "${controller.city.value} ، ${controller.country.value}",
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
      Tab(text: "مشاريعي"),
      Tab(text: "الملف الشخصي"),
    ],
  );
}

Widget _buildTabBarView() {
  return SizedBox(
    height: 400.h, // Adjust height as needed
    child: TabBarView(
      children: [
        PorProject(),
        ProfileTab(),
      ],
    ),
  );
}

// دالة لإظهار الـ Dialog لتأكيد الخروج
Future<void> _showLogoutDialog(BuildContext context) async {
  return showDialog<void>(
    context: context,
    barrierDismissible: false, // لا يمكن إغلاق الـ Dialog إلا من خلال الأزرار
    builder: (BuildContext context) {
      return AlertDialog(
        // تغيير خلفية الـ Dialog
        title: Text(
          textAlign: TextAlign.center,
          'تأكيد تسجيل الخروج',
          style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryColor // تغيير لون النص
              ),
        ),
        content: Text(
          textAlign: TextAlign.end,
          'هل أنت متأكد أنك تريد تسجيل الخروج؟',
          style: TextStyle(
            fontSize: 15.sp,
            color: AppColors.textcolor,
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: Text(
              'إلغاء',
              style: TextStyle(
                  color: AppColors.secondaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12.sp),
            ),
            onPressed: () {
              Navigator.of(context).pop(); // إغلاق الـ Dialog
            },
          ),
          TextButton(
            child: Text(
              'تأكيد',
              style: TextStyle(
                  color: AppColors.secondaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 15.sp),
            ),
            onPressed: () async {
              Navigator.of(context).pop();
              await logout();
              // إغلاق الـ Dialog بعد تنفيذ الخروج
            },
          ),
        ],
      );
    },
  );
}

Future<void> _showAddContractorDialog(BuildContext context) {
  final ProfileOwnPageController controller =
      Get.put(ProfileOwnPageController());
  TextEditingController contractorCodeController = TextEditingController();

  return Get.defaultDialog(
    title: '', // عنوان فارغ
    content: Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.all(5.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'إضافة متعهد',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textcolorhome,
              ),
            ),
            SizedBox(height: 10.h),
            Obx(() {
              if (controller.broker.value == 0) {
                return TextField(
                  controller: contractorCodeController,
                  decoration: InputDecoration(
                    labelText: 'أدخل كود المتعهد',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15.r),
                      borderSide: BorderSide(color: AppColors.primaryColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15.r),
                      borderSide: BorderSide(color: AppColors.secondaryColor),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                );
              } else {
                return Text(
                  'لا يمكن إضافة متعهد آخر',
                  style: TextStyle(color: AppColors.textcolorhome),
                );
              }
            }),
            SizedBox(height: 20.h),
            Obx(() {
              if (controller.broker.value == 0) {
                return ElevatedButton(
                  onPressed: controller.isLoading.value
                      ? null // تعطيل الزر أثناء التحميل
                      : () {
                          String brokerCode = contractorCodeController
                              .text; // افترض أن لديك حقل إدخال لهذا
                          if (brokerCode.isNotEmpty) {
                            controller.addBroker(brokerCode);
                          } else {
                            Get.snackbar("خطأ", "يرجى إدخال كود المتعهد.");
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                    padding:
                        EdgeInsets.symmetric(vertical: 10.h, horizontal: 100.w),
                  ),
                  child: controller.isLoading.value
                      ? CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ) // عرض مؤشر التحميل
                      : Text(
                          'إضافة',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                );
              }
              return Container(); // لا تعرض زر الإضافة إذا broker != 0
            }),
          ],
        ),
      ),
    ),
  );
}

// دالة لتسجيل الخروج
Future<void> logout() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.remove('token'); // حذف التوكن
  await prefs.remove('userName'); // حذف اسم المستخدم
  await prefs.remove('userEmail'); // حذف البريد الإلكتروني
  await prefs.remove('userId'); // حذف ID المستخدم
  await prefs.setBool('isLoginCompleted', false); // تحديث حالة تسجيل الدخول

  // بعد تسجيل الخروج، توجيه المستخدم إلى شاشة تسجيل الدخول
  Get.offAllNamed('/Signup'); // استخدم Get.offAllNamed لإزالة جميع الشاشات
}

Future<void> addContractor(String code) async {
  if (code.isNotEmpty) {
    // هنا يمكنك إضافة الكود إلى قاعدة البيانات أو إجراء أي معالجة مطلوبة
    Get.snackbar('نجاح', 'تم إضافة المتعهد بنجاح!');
  } else {
    Get.snackbar('خطأ', 'يرجى إدخال كود صحيح.');
  }
}
