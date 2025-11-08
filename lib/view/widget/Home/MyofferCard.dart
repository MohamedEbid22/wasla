import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/widget/Home/IconDownProjectCard.dart';
import 'package:intl/intl.dart' as intl;

class MyOfferCard extends StatelessWidget {
  const MyOfferCard({
    super.key,
    required this.description,
    required this.cost,
    required this.willPay,
    required this.deadline,
    required this.date,
    required this.titile,
    required this.onTap,
  });

  final String description;
  final int cost;
  final double willPay;
  final int deadline;
  final String date;
  final String titile;
  final Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 15.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Center(
                child: Text(
                  titile,
                  style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.textcolorhome,
                      fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 15.h),
              Text(
                description,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.textcolor,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 15.h),
              Divider(color: Colors.grey[300]),
              SizedBox(height: 10.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    Icons.arrow_back_ios,
                    color: AppColors.secondaryColor,
                    size: 20.sp,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      IconDownProjectCard(
                        icon: Icons.attach_money,
                        text: 'المبلغ المعروض: $cost',
                      ),
                      SizedBox(height: 8.h),
                      IconDownProjectCard(
                        icon: Icons.money_off_csred_rounded,
                        text: 'المبلغ بعد الخصم: $willPay',
                      ),
                      SizedBox(height: 8.h),
                      IconDownProjectCard(
                        icon: Icons.timelapse,
                        text: 'المدة: ${_getDurationText(deadline)}',
                      ),
                      SizedBox(height: 8.h),
                      IconDownProjectCard(
                        icon: Icons.access_time_rounded,
                        text: _convertDateToTimeAgo(date),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getDurationText(int days) {
    if (days == 1) return 'يوم';
    if (days == 2) return 'يومان';
    if (days >= 3 && days <= 10) return '$days أيام';
    return '$days يوم';
  }

  String _convertDateToTimeAgo(String dateStr) {
    try {
      final now = DateTime.now();
      final inputDate = intl.DateFormat('MM-dd-yy : HH:mm').parse(dateStr);
      final diff = now.difference(inputDate);

      if (diff.inDays < 1) {
        if (diff.inHours < 1) {
          return 'منذ ${diff.inMinutes} دقيقة';
        }
        return 'منذ ${diff.inHours} ساعة';
      } else if (diff.inDays == 1) {
        return 'منذ يوم';
      } else if (diff.inDays == 2) {
        return 'منذ يومين';
      } else if (diff.inDays <= 10) {
        return 'منذ ${diff.inDays} أيام';
      } else {
        return 'منذ ${diff.inDays} يوم';
      }
    } catch (e) {
      return 'غير محدد';
    }
  }
}
