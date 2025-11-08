import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:waslaa/core/class/statusrequest.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class HandlingDataView extends StatelessWidget {
  final StatusRequest statusRequest;
  final Widget widget;

  const HandlingDataView({
    Key? key,
    required this.statusRequest,
    required this.widget,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return statusRequest == StatusRequest.loading
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SpinKitFadingCircle(
                  color: AppColors.primaryColor, // لون اللودينج
                  size: 50.sp, // حجم اللودينج باستخدام ScreenUtil
                ),
                SizedBox(height: 20.h),
                Text(
                  '.. جارٍ التحميل', // النص بالعربية
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: AppColors.textcolor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          )
        : statusRequest == StatusRequest.offlinefailure
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.wifi_off,
                      size: 50.sp,
                      color: AppColors.secondaryColor,
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      'لا يوجد اتصال بالإنترنت',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: AppColors.textcolorhome,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              )
            : statusRequest == StatusRequest.serverfailure
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cloud_off,
                          size: 50.sp,
                          color: AppColors.secondaryColor,
                        ),
                        SizedBox(height: 20.h),
                        Text(
                          'خطأ في الخادم. الرجاء المحاولة لاحقًا.',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: AppColors.textcolorhome,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  )
                : statusRequest == StatusRequest.failure
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error,
                              size: 50.sp,
                              color: AppColors.secondaryColor,
                            ),
                            SizedBox(height: 20.h),
                            Text(
                              'حدث خطأ ما!',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: AppColors.textcolorhome,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      )
                    : widget;
  }
}
