import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/snackbar/snackbar.dart';

/// ✅ **دالة لعرض رسائل الخطأ أو النجاح**
void showSnackbar(String title, String message, {bool isSuccess = false}) {
  Get.snackbar(
    title,
    message,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: isSuccess ? Colors.green : Colors.red,
    titleText: Text(
      title,
      style: TextStyle(
          fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15.sp),
      textDirection: TextDirection.rtl,
    ),
    messageText: Text(
      message,
      style: TextStyle(color: Colors.white, fontSize: 13.sp),
      textDirection: TextDirection.rtl,
    ),
  );
}
