import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waslaa/controller/Home/ProfileOWNPageController.dart';
import 'package:waslaa/core/constant/Colors.dart';

class DrawerHome extends StatelessWidget {
  const DrawerHome({super.key});

  @override
  Widget build(BuildContext context) {
    ProfileOwnPageController controller = Get.put(ProfileOwnPageController());
    return Drawer(
      child: Directionality(
        textDirection: TextDirection.rtl, // ضبط اتجاه النصوص
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _buildDrawerHeader(),
            _buildListTile(
              context,
              Icons.home,
              'الرئيسية',
              onTap: () {
                Get.back();
              },
            ),
            _buildListTile(
              context,
              Icons.person,
              'الملف الشخصي',
              onTap: () {
                Get.toNamed("/ProfileGusetPage");
              },
            ),
            Obx(() => controller.typeuser.value != 0
                ? Column(
                    children: [
                      if (controller.typeuser.value != 0) ...[
                        _buildListTile(
                          context,
                          Icons.business,
                          (controller.typeuser.value == 1)
                              ? 'مشاريعي'
                              : 'عروضي',
                          onTap: () {
                            if (controller.typeuser.value == 1) {
                              Get.toNamed("/MyDealPage");
                            } else {
                              Get.toNamed("/MyOffersPage");
                            }
                          },
                        ),
                      ],
                      _buildListTile(
                        context,
                        Icons.account_balance,
                        'رصيدي',
                        onTap: () {
                          Get.toNamed("/BalancePage");
                        },
                      ),
                    ],
                  )
                : Container()), // إضافة Container فارغ إذا لم يكن الشرط متحققًا
            const Divider(), // فاصل بين الأقسام
            _buildListTile(
              context,
              Icons.logout,
              'تسجيل الخروج',
              onTap: () async {
                await _showLogoutDialog(context);
              },
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerHeader() {
    return DrawerHeader(
      decoration: const BoxDecoration(
        color: Color(0xFF011B5E),
      ),
      padding: EdgeInsets.zero,
      child: Transform.scale(
        scale: 1.1, // زود القيمة لو لسه في حواف
        child: Image.asset(
          'assets/images/wlogo.png',
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        ),
      ),
    );
  }

  Widget _buildListTile(BuildContext context, IconData icon, String title,
      {required VoidCallback onTap}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 15.h), // تباعد عمودي متساوي
      child: ListTile(
        leading: Icon(
          icon,
          color: AppColors.secondaryColor, // تخصيص لون الأيقونة
        ),
        title: Text(
          title,
          style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textcolorhome),
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: EdgeInsets.all(20.h),
      child: Column(
        children: [
          SizedBox(height: 10.h), // تباعد في الأعلى
          Text(
            'نسخة 1.0',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey,
            ),
          ),
          SizedBox(height: 10.h), // تباعد بين النصوص
          Text(
            'جميع الحقوق محفوظة © 2024',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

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
              color: AppColors.primaryColor, // تغيير لون النص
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
                  fontSize: 12.sp,
                ),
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
                  fontSize: 15.sp,
                ),
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                await logout();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // مسح جميع البيانات المخزنة
    await prefs.clear(); // هذا سيقوم بمسح جميع المفاتيح والبيانات المخزنة

    // تحديث حالة تسجيل الدخول
    await prefs.setBool(
        'isLoginCompleted', false); // تعيين حالة تسجيل الدخول إلى false
    await prefs.setBool(
        'isOnboardingCompleted', false); // تعيين حالة تسجيل الدخول إلى false

    // بعد تسجيل الخروج، توجيه المستخدم إلى شاشة تسجيل الدخول
    Get.offAllNamed('/Signup'); // استخدم Get.offAllNamed لإزالة جميع الشاشات
  }
}
