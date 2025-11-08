import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:waslaa/core/constant/Colors.dart';

class Appbarprojectdetalis extends StatelessWidget
    implements PreferredSizeWidget {
  final Function()? onPressed;
  final Function()? onPressedstop;
  final Widget icon;
  final int stata;
  const Appbarprojectdetalis(
      {super.key,
      this.onPressed,
      this.onPressedstop,
      required this.icon,
      required this.stata});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.primaryColor,
      elevation: 0,
      title: Text(
        'تفاصيل المشروع',
        style: TextStyle(
          fontSize: 22.sp,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      centerTitle: true,
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [
        IconButton(
            icon: Icon(Icons.edit, color: Colors.white, size: 24.w),
            onPressed: onPressed),
        IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('هل أنت متأكد؟',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryColor)),
                  content: Text(
                      stata == 4
                          ? 'هل ترغب في إعادة رفع المشروع مجدداً؟'
                          : 'هل ترغب في ايقاف هذا المشروع؟',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 15.sp, color: AppColors.textcolor)),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text('إلغاء',
                          style: TextStyle(
                              color: AppColors.secondaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12.sp)),
                    ),
                    TextButton(
                      onPressed: onPressedstop,
                      child: Text(stata == 4 ? 'إعادة رفع' : 'إيقاف',
                          style: TextStyle(
                              color: AppColors.secondaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 15.sp)),
                    ),
                  ],
                ),
              );
            },
            icon:
                icon //Icon(Icons.cancel_outlined, color: Colors.white, size: 24.w)
            ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
