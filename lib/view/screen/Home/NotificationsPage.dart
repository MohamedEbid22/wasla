import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' as intl;
import 'package:waslaa/controller/Home/NotificationsController.dart';
import 'package:waslaa/controller/Home/ProfileOWNPageController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/screen/Home/HomeScreen.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    NotificationsController controller = Get.put(NotificationsController());
    ProfileOwnPageController controllerr = Get.put(ProfileOwnPageController());

    Future<void> _refreshData() async {
      Get.put(NotificationsController());
      final NotificationsController controller =
          Get.find<NotificationsController>();
      await controller.fetchNotifications();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'الإشعارات',
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
        backgroundColor: AppColors.primaryColor,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: AppColors.primaryColor,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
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

              int typeUser = controllerr.typeuser.value;
              final allNotifications = controller.notifications;

              return Column(
                crossAxisAlignment: typeUser == 0
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  if (typeUser == 0)
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.notifications_rounded,
                              size: 80.sp,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 20.h),
                            Text(
                              'لا توجد إشعارات',
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textcolorhome,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10.w),
                              child: Text(
                                'لتتمكن من عرض الإشعارات، يجب عليك تسجيل الدخول أولاً.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  color:
                                      AppColors.textcolorhome.withOpacity(0.7),
                                ),
                              ),
                            ),
                            SizedBox(height: 30.h),
                            ElevatedButton(
                              onPressed: () {
                                Get.toNamed("/LoginScreen");
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.secondaryColor,
                                padding: EdgeInsets.symmetric(
                                    horizontal: 30.w, vertical: 12.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25.r),
                                ),
                              ),
                              child: Text(
                                'تسجيل الدخول',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (allNotifications.isEmpty)
                    Expanded(
                      child: Center(
                        child: Text(
                          'لا توجد إشعارات',
                          style: TextStyle(
                            fontSize: 18.sp,
                            color: AppColors.textcolorhome.withOpacity(0.7),
                          ),
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: Obx(() => ListView.builder(
                            itemCount: allNotifications.length,
                            itemBuilder: (context, index) {
                              final notification = allNotifications[index];
                              return NotificationCard(
                                body: notification['body'],
                                time: notification['created_at'],
                                onNavigate: () {
                                  switch (notification['type']) {
                                    case 'deal_request':
                                      Get.toNamed("/NotificationsPage");
                                      break;
                                    case 'deal':
                                      Get.toNamed("/MyDealPage");
                                      break;
                                    case 'message':
                                      Get.offAll(() =>
                                          const HomeScreen(initialIndex: 3));
                                      break;
                                    case 'account':
                                      Get.offAll(() =>
                                          const HomeScreen(initialIndex: 0));
                                      break;
                                    default:
                                      break;
                                  }
                                },
                                notificationId: notification['id'],
                                onMarkAsRead: () => controller.markAsRead(),
                                isRead: notification['is_read'] == 1,
                              );
                            },
                          )),
                    ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

class NotificationCard extends StatefulWidget {
  final String body;
  final String time; // in ISO format
  final VoidCallback onNavigate;
  final dynamic onMarkAsRead;
  final dynamic notificationId;
  final bool isRead; // جديد

  const NotificationCard({
    required this.body,
    required this.time,
    required this.onNavigate,
    required this.notificationId,
    required this.onMarkAsRead,
    required this.isRead,
  });

  @override
  _NotificationCardState createState() => _NotificationCardState();
}

class _NotificationCardState extends State<NotificationCard> {
  NotificationsController controller = Get.put(NotificationsController());

  bool _expanded = false;

  String getFormattedTime(String isoTime) {
    final dateTime = DateTime.parse(isoTime).toLocal();
    return intl.DateFormat('yyyy-MM-dd – hh:mm a', 'ar_EG').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    final previewText = widget.body.length > 27
        ? widget.body.substring(0, 27) + '...'
        : widget.body;

    return Card(
      elevation: 4,
      margin: EdgeInsets.symmetric(vertical: 12.h, horizontal: 10.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      shadowColor: Colors.black26,
      child: Padding(
        padding: EdgeInsets.all(18.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon Container
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  padding: EdgeInsets.all(12.w),
                  child: Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.secondaryColor,
                    size: 28.sp,
                  ),
                ),

                SizedBox(width: 14.w),

                // Text Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedSize(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                        child: Text(
                          _expanded ? widget.body : previewText,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                            height: 1.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (_expanded)
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 16.sp,
                              color: Colors.grey.shade500,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              getFormattedTime(widget.time),
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),

                // Navigate Arrow
                InkWell(
                  onTap: widget.onNavigate,
                  borderRadius: BorderRadius.circular(50.r),
                  child: Padding(
                    padding: EdgeInsets.all(8.w),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: 26.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 18.h),

            // Show More / Less Button
            Center(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _expanded = !_expanded;
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.primaryColor, width: 1),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _expanded ? 'عرض أقل' : 'عرض المزيد',
                        style: TextStyle(
                          color: AppColors.primaryColor,
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Icon(
                        _expanded ? Icons.expand_less : Icons.expand_more,
                        color: AppColors.primaryColor,
                        size: 22.sp,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
