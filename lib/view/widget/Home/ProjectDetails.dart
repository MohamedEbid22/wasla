import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:waslaa/core/constant/Colors.dart';

class ProjectDetails extends StatelessWidget {
  final Map<String, dynamic> projectData;
  final int user;

  const ProjectDetails(
      {required this.projectData, Key? key, required this.user})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    int status = projectData['status'] ?? -1;
    String startDateStr = projectData['deal_active_open_time'] ?? 'غير محدد';
    String budget =
        projectData['active_deal_request']?['cost']?.toString() ?? 'غير محدد';
    String avgOffers = projectData['avgOffers'] ?? 'غير محدد';
    int numOffers = projectData['deal_requests']?.length ?? 0;

    String statusText;
    switch (status) {
      case 0:
      case 1:
        statusText = 'مفتوح';
        break;
      case 2:
        statusText = 'قيد التنفيذ';
        break;
      case 3:
        statusText = 'مكتمل';
        break;
      default:
        statusText = 'غير محدد';
    }

    String durationText =
        _getDurationText(projectData['deidline']); // تأكد من اسم المفتاح
    String offersText = _getOffersText(numOffers);
    String publishedDateText =
        convertTimeAgoToArabic(projectData['date'] ?? 'غير محدد');

// حساب endDate بناءً على startDate و durationText
    String endDateStr;

    if (startDateStr != 'غير محدد' &&
        int.tryParse("$projectData['deidline']") != null) {
      DateTime startDate = DateTime.parse(startDateStr);
      int durationDays = int.parse("$projectData['deidline']");
      DateTime calculatedEndDate = startDate.add(Duration(days: durationDays));
      endDateStr = calculatedEndDate.toString().split(' ')[0]; // التاريخ فقط
    } else {
      endDateStr = 'غير محدد';
    }
    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildInfoRow(': حالة المشروع', statusText),
          if (status == 0 || status == 1) ...[
            _buildInfoRow(': تاريخ النشر', publishedDateText),
            _buildInfoRow(': الميزانية',
                "\$${projectData['min_cost']} - \$${projectData['max_cost']}"),
            _buildInfoRow(': مدة التنفيذ', durationText),
            _buildInfoRow(': متوسط العروض', avgOffers),
            _buildInfoRow(': عدد العروض', offersText),
          ] else if (status == 2 || status == 3 && user == 1) ...[
            _buildInfoRow(': تاريخ البدء', startDateStr),
            _buildInfoRow(': تاريخ الانتهاء', endDateStr),
            _buildInfoRow(': الميزانية', "${budget} \$"),
          ],
        ],
      ),
    );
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

  String _getOffersText(int numOffers) {
    if (numOffers == 1) return 'عرض واحد';
    if (numOffers == 0) return 'لا يوجد عروض';
    if (numOffers == 2) return 'عرضان';
    if (numOffers >= 3 && numOffers <= 10) return '$numOffers عروض';
    return '$numOffers عرض';
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 7.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 15.sp,
                color: AppColors.textcolor,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textcolorhome,
            ),
          ),
        ],
      ),
    );
  }
}
