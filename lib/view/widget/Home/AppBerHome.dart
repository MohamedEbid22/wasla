import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/HomeController.dart';
import 'package:waslaa/controller/Home/NotificationsController.dart';
import 'package:waslaa/controller/Home/ProfileOWNPageController.dart';
import 'package:waslaa/core/constant/Colors.dart';

class AppBarHome extends StatelessWidget implements PreferredSizeWidget {
  const AppBarHome({
    super.key,
    required this.onPressedIconPerson,
    required this.onPressedIconNotifications,
  });

  final Function()? onPressedIconPerson;
  final Function()? onPressedIconNotifications;

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.put(HomeController());
    final NotificationsController notificationsController =
        Get.put(NotificationsController());

    return AppBar(
      backgroundColor: AppColors.primaryColor,
      iconTheme: IconThemeData(
        color: AppColors.secondaryColor,
        size: 25.sp,
      ),
      title: Obx(() {
        int unreadCount = notificationsController.notifications
            .where((n) => n['is_read'] == 0)
            .length;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                IconButton(
                  icon: CircleAvatar(
                    radius: 20.r,
                    backgroundColor: AppColors.secondaryColor,
                    child: _buildProfileWidget(controller.typeuser.value),
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: onPressedIconPerson,
                ),
                SizedBox(width: 10.w),
                Text(
                  _getUserTypeText(
                      controller.typeuser.value, controller.userName.value),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(width: 10.w),
            IconButton(
              icon: Stack(
                children: [
                  Icon(
                    Icons.notifications,
                    size: 25.sp,
                    color: AppColors.secondaryColor,
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          unreadCount.toString(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              onPressed: onPressedIconNotifications,
            ),
          ],
        );
      }),
      centerTitle: true,
    );
  }

  String _getUserTypeText(int userType, String name) {
    switch (userType) {
      case 0:
        return 'ضيف';
      case 1:
        return name;
      case 2:
        return name; // استبدلها باسم المستخدم الفعلي
      default:
        return 'غير معروف';
    }
  }

  Widget _buildProfileWidget(int userType) {
    final ProfileOwnPageController profileController =
        Get.put(ProfileOwnPageController());

    // التعامل مع الأنواع المختلفة للمستخدم
    switch (userType) {
      case 0:
        return const Icon(
          Icons.person,
          color: Colors.white,
        );
      case 1:
      case 2:
        if (profileController.profileImage.value.isNotEmpty) {
          return CircleAvatar(
            backgroundImage: NetworkImage(
              "https://wasla.icanforsoftware.com${profileController.profileImage.value}",
            ),
          );
        } else {
          return const Icon(
            Icons.person,
            color: Colors.white,
          );
        }
      default:
        return const Icon(
          Icons.person,
          color: Colors.white,
        );
    }
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}
