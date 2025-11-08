import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/widget/Home/IconDownProjectCard.dart';

class DealCard extends StatelessWidget {
  const DealCard({
    super.key,
    required this.onTap,
    required this.title,
    required this.description,
    required this.publisher,
    required this.date,
    required this.offers,
  });

  final Function()? onTap;
  final String title;
  final String description;
  final String publisher;
  final String date;
  final int offers; // Change type to int

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textcolorhome,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10.h),
              Text(
                description,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.textcolor,
                ),
                textAlign: TextAlign.right,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.rtl,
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
                    mainAxisAlignment:
                        MainAxisAlignment.start, // أو MainAxisAlignment.center
                    children: [
                      IconDownProjectCard(
                        icon: Icons.local_offer,
                        text: _getOffersText(offers),
                      ),
                      SizedBox(height: 8.h),
                      IconDownProjectCard(
                        icon: Icons.access_time_rounded,
                        text: convertTimeAgoToArabic(date),
                      ),
                    ],
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getOffersText(int offers) {
    if (offers == 0) {
      return "أضف أول عرض";
    } else if (offers == 1) {
      return "عرض واحد";
    } else if (offers == 2) {
      return "عرضان";
    } else if (offers >= 3 && offers <= 10) {
      return '$offers عروض';
    } else {
      return "$offers عرض"; // For 3 or more
    }
  }

  String convertTimeAgoToArabic(String timeAgoText) {
    if (timeAgoText.isEmpty) return 'غير محدد';

    List<String> parts = timeAgoText.split(' ');
    if (parts.length < 2) return 'غير محدد';

    int number = int.tryParse(parts[0]) ?? 0;
    String unit = parts[1];

    Map<String, String> singularUnits = {
      "second": "ثانية",
      "seconds": "ثانية",
      "minute": "دقيقة",
      "minutes": "دقيقة",
      "hour": "ساعة",
      "hours": "ساعة",
      "day": "يوم",
      "days": "يوم",
      "week": "أسبوع",
      "weeks": "أسبوع",
      "month": "شهر",
      "months": "شهر",
      "year": "سنة",
      "years": "سنة",
    };

    Map<String, String> dualUnits = {
      "second": "ثانيتين",
      "seconds": "ثانيتين",
      "minute": "دقيقتين",
      "minutes": "دقيقتين",
      "hour": "ساعتين",
      "hours": "ساعتين",
      "day": "يومين",
      "days": "يومين",
      "week": "أسبوعين",
      "weeks": "أسبوعين",
      "month": "شهرين",
      "months": "شهرين",
      "year": "سنتين",
      "years": "سنتين",
    };

    Map<String, String> pluralUnits = {
      "second": "ثوانٍ",
      "seconds": "ثوانٍ",
      "minute": "دقائق",
      "minutes": "دقائق",
      "hour": "ساعات",
      "hours": "ساعات",
      "day": "أيام",
      "days": "أيام",
      "week": "أسابيع",
      "weeks": "أسابيع",
      "month": "أشهر",
      "months": "أشهر",
      "year": "سنوات",
      "years": "سنوات",
    };

    String translatedUnit = singularUnits[unit] ?? unit;

    if (number == 1) {
      return "منذ $number $translatedUnit";
    } else if (number == 2) {
      return "منذ ${dualUnits[unit] ?? "$number $translatedUnit"}";
    } else if (number >= 3 && number <= 10) {
      return "منذ $number ${pluralUnits[unit] ?? translatedUnit}";
    }

    return "منذ $number $translatedUnit";
  }

  String _getDurationText(dynamic duration) {
    if (duration == null) return 'غير محدد';
    int days = int.tryParse(duration.toString()) ?? 0;
    if (days == 1) return 'يوم';
    if (days == 2) return 'يومان';
    if (days >= 3 && days <= 10) return '$days أيام';
    return '$days يوم';
  }
}
