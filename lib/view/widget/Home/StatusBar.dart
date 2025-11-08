import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StatusBar extends StatelessWidget {
  final int status; // حالة المشروع (عدد صحيح)

  const StatusBar({required this.status, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusText;

    // تحديد لون الحالة والنص بناءً على قيمة status
    switch (status) {
      case 0:
      case 1:
        statusColor = Colors.green;
        statusText = 'مفتوح';
        break;
      case 2:
        statusColor = const Color.fromARGB(255, 217, 176, 11);
        statusText = 'قيد التنفيذ';
        break;
      case 3:
        statusColor = Colors.red;
        statusText = 'مكتمل';
        break;
      case 7:
        statusColor = const Color.fromARGB(255, 255, 17, 0);
        statusText = 'تم غلق هذا المشروع';
        break;
      default:
        statusColor = Colors.grey;
        statusText = 'غير محدد';
    }

    // تصميم واجهة StatusBar
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 10.h),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 10.w,
            height: 10.h,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            statusText,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: statusColor,
            ),
          ),
        ],
      ),
    );
  }
}
