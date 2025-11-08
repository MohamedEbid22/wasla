import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:waslaa/controller/Home/AllDealDetailsController.dart';
import 'package:waslaa/controller/Home/MyDealsController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/widget/Home/OfferItem.dart';
import 'package:waslaa/view/widget/Home/ProjectDetails.dart';
import 'package:waslaa/view/widget/Home/SectionTitle.dart';
import 'package:waslaa/view/widget/Home/StatusBar.dart';
import 'package:waslaa/view/widget/Home/TextSection.dart';
import 'package:waslaa/view/widget/Home/appbarProjectDetalis.dart';

class MyDealDetails extends StatelessWidget {
  final Map<String, dynamic> projectData;

  const MyDealDetails({required this.projectData, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    MyDealsController controller = Get.put(MyDealsController());
    Map<String, dynamic> projectData = Get.arguments;
    Get.put(AllDealDetailsController());
    List<Map<String, dynamic>> filteredOffers = [];

    var dealRequests = projectData['deal_requests'];

    int projectStatus = projectData['status'];

    if (dealRequests is List) {
      filteredOffers = dealRequests
          .whereType<Map<String, dynamic>>()
          .where((offer) =>
              projectStatus == 2 ? offer['status'] == 4 : offer['status'] == 1)
          .toList();
    } else if (dealRequests is Map<String, dynamic>) {
      filteredOffers = dealRequests.values
          .whereType<Map<String, dynamic>>()
          .where((offer) =>
              projectStatus == 2 ? offer['status'] == 4 : offer['status'] == 1)
          .toList();
    }

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: Appbarprojectdetalis(
        onPressed: () {
          if (projectData['status'] == 0 ||
              projectData['status'] == 1 ||
              projectData['status'] == 4) {
            Get.toNamed('/EditDealPage', arguments: projectData);
          } else {
            Get.snackbar(
              "خظا",
              "لا يمكنك التعديل في هذه المرحلة",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red,
              titleText: Text(
                "خظا",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 15.sp,
                ),
                textDirection: TextDirection.rtl,
              ),
              messageText: Text(
                "لا يمكنك التعديل في هذه المرحلة",
                style: TextStyle(color: Colors.white, fontSize: 13.sp),
                textDirection: TextDirection.rtl,
              ),
            );
          }
        },
        onPressedstop: () {
          if (projectData['status'] == 0 ||
              projectData['status'] == 1 ||
              projectData['status'] == 4) {
            controller.actionOnDeal(projectData['id'], 4);
            if (projectData['status'] == 4) {
              controller.actionOnDeal(projectData['id'], 0);
            }
            Get.back();
          } else {
            Get.snackbar(
              "خطأ",
              "لا يمكنك ايقاف هذا في هذه المرحلة",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red,
              titleText: Text(
                "خطأ",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 15.sp,
                ),
                textDirection: TextDirection.rtl,
              ),
              messageText: Text(
                "لا يمكنك ايقاف هذا في هذه المرحلة",
                style: TextStyle(color: Colors.white, fontSize: 13.sp),
                textDirection: TextDirection.rtl,
              ),
            );
          }
        },
        icon: projectData['status'] == 4
            ? Icon(Icons.upload_sharp, color: Colors.white, size: 24.w)
            : Icon(Icons.cancel_outlined, color: Colors.white, size: 24.w),
        stata: projectData['status'],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusBar(status: projectData['status'] ?? 'مفتوح'),
              SizedBox(height: 20.h),
              const SectionTitle(title: 'وصف المشروع'),

              SizedBox(height: 10.h),

              TextSection(
                  text: projectData['description'] ?? 'لا يوجد وصف للمشروع'),
              SizedBox(height: 10.h),

              const SectionTitle(title: 'المهارات المطلوبة'),
              SizedBox(height: 10.h),
              SkillsContainer(
                  skills:
                      List<Map<String, dynamic>>.from(projectData["skills"])),
              SizedBox(height: 10.h),
              const SectionTitle(title: 'تفاصيل المشروع'),
              SizedBox(height: 10.h),
              ProjectDetails(
                projectData: projectData,
                user: 1,
              ),
              // إضافة قسم جديد في الصفحة لعرض الملفات
              if (projectData['files'] != null &&
                  projectData['files'].isNotEmpty) ...[
                SizedBox(height: 20.h),
                const SectionTitle(title: 'الملفات المرفقة'),
                SizedBox(height: 10.h),
                ListView.separated(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: projectData['files'].length,
                  separatorBuilder: (context, index) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) {
                    final file = projectData['files'][index];
                    return FileItem(file: file);
                  },
                ),
              ],
              SizedBox(height: 20.h),
              if (projectStatus == 2) const SectionTitle(title: 'المستقل'),
              SizedBox(height: 10.h),
              filteredOffers.isEmpty
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                        child: Text(
                          "لا يوجد عروض متاحة الان",
                          style: TextStyle(fontSize: 18.sp, color: Colors.grey),
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: filteredOffers.length,
                      separatorBuilder: (context, index) =>
                          SizedBox(height: 10.h),
                      itemBuilder: (context, index) {
                        final offer =
                            filteredOffers[index]; // Get the offer data
                        return OfferItem(
                          offer: offer,
                          deal_id: projectData['id'],
                          status: projectData['status'],
                          user: 1, //لو user=١ دا معنا ان دا صاحب المشروع
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class SkillChip extends StatelessWidget {
  final String skill; // تغيير النوع ليكون String فقط

  const SkillChip({required this.skill, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(
        skill, // استخدام النص مباشرة
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
      ),
      backgroundColor:
          const Color.fromARGB(255, 127, 127, 127).withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.r),
      ),
    );
  }
}

class SkillsDisplay extends StatelessWidget {
  final List<Map<String, dynamic>> skills;

  const SkillsDisplay({required this.skills, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.0,
      children: skills
          .map((skill) =>
              SkillChip(skill: skill["skill"].toString())) // استخراج النص
          .toList(),
    );
  }
}

class SkillsContainer extends StatelessWidget {
  final List<Map<String, dynamic>> skills;

  const SkillsContainer({required this.skills, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 500.w,
      padding: EdgeInsets.all(8.0.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
            child: Wrap(
              spacing: 10.0.w,
              runSpacing: 10.0.h,
              children: skills
                  .map((skill) => SkillChip(skill: skill["skill"]))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class FileItem extends StatelessWidget {
  final Map<String, dynamic> file;

  const FileItem({required this.file, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // تجهيز الرابط النهائي بإضافة السيرفر قبل رابط الملف
    final String fullUrl = "https://wasla.icanforsoftware.com${file['url']}";
    final Uri fileUri = Uri.parse(Uri.encodeFull(fullUrl)); // 🔥 الحل هنا

    return InkWell(
      onTap: () async {
        print("Original URL: ${file['url']}");
        print("Encoded URL: $fileUri");

        if (await canLaunchUrl(fileUri)) {
          await launchUrl(fileUri, mode: LaunchMode.inAppWebView);
        } else {
          Get.snackbar("خطأ", "لا يمكن فتح الملف",
              snackPosition: SnackPosition.BOTTOM);
        }
      },
      child: Container(
        padding: EdgeInsets.all(12.w),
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
        child: Row(
          children: [
            Icon(Icons.picture_as_pdf, color: Colors.red, size: 24.w),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                file['url'].split('/').last, // استخراج اسم الملف فقط
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.download_rounded,
                color: AppColors.textcolor, size: 24.w),
          ],
        ),
      ),
    );
  }
}
