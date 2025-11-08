import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:waslaa/controller/Home/AllDealDetailsController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/widget/Home/OfferItem.dart';
import 'package:waslaa/view/widget/Home/ProjectDetails.dart';
import 'package:waslaa/view/widget/Home/ProjectOwnerDetails.dart';
import 'package:waslaa/view/widget/Home/SectionTitle.dart';
import 'package:waslaa/view/widget/Home/StatusBar.dart';
import 'package:waslaa/view/widget/Home/TextSection.dart';

class AllDelasDetailsPage extends StatelessWidget {
  const AllDelasDetailsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AllDealDetailsController controller =
        Get.put(AllDealDetailsController());

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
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
      ),
      body: Obx(
        () => controller.isLoading.value
            ? Center(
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
              )
            : Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      StatusBar(status: controller.status.value),
                      SizedBox(height: 20.h),
                      const SectionTitle(title: 'وصف المشروع'),
                      SizedBox(height: 10.h),
                      TextSection(text: controller.description.value),
                      SizedBox(height: 10.h),
                      const SectionTitle(title: 'المهارات المطلوبة'),
                      SizedBox(height: 10.h),
                      SkillsContainer(
                          skills: List<Map<String, dynamic>>.from(
                              controller.skills)),
                      SizedBox(height: 10.h),
                      const SectionTitle(title: 'تفاصيل المشروع'),
                      SizedBox(height: 10.h),
                      ProjectDetails(
                        projectData: controller.projectDataDetails,
                        user: 0,
                      ),
                      SizedBox(height: 10.h),
                      if (controller.projectData.containsKey('user_name') &&
                          controller.projectData['user_name'] != null &&
                          controller.projectData['user_name']
                              .toString()
                              .isNotEmpty) ...[
                        const SectionTitle(title: 'صاحب المشروع'),
                        SizedBox(height: 10.h),
                        ProjectOwnerDetails(
                          projectData: controller.projectData,
                        ),
                      ],
                      if (controller.files.isNotEmpty) ...[
                        SizedBox(height: 20.h),
                        const SectionTitle(title: 'الملفات المرفقة'),
                        SizedBox(height: 10.h),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: controller.files.length,
                          separatorBuilder: (context, index) =>
                              SizedBox(height: 10.h),
                          itemBuilder: (context, index) {
                            final file = controller.files[index];
                            return FileItem(file: file);
                          },
                        ),
                      ],
                      SizedBox(height: 25.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (controller.typeuser.value == 2)
                            ElevatedButton.icon(
                              onPressed: () {
                                showAddOfferDialog(
                                    controller.projectData['id']);
                              },
                              icon: Icon(Icons.add, color: Colors.white),
                              label: Text(
                                "إضافة عرض",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.secondaryColor,
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12.w, vertical: 8.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                              ),
                            ),
                          Spacer(), // يفصل بين الزر والعنوان
                          const SectionTitle(title: 'العروض المقدمة'),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      controller.deal_requests.isEmpty
                          ? Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 10.h),
                                child: Text(
                                  "لا يوجد عروض متاحة الان",
                                  style: TextStyle(
                                      fontSize: 18.sp, color: Colors.grey),
                                ),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: controller.deal_requests.length,
                              separatorBuilder: (context, index) =>
                                  SizedBox(height: 10.h),
                              itemBuilder: (context, index) {
                                final offer = controller.deal_requests[index];
                                return OfferItem(
                                  offer: offer,
                                  deal_id: 0,
                                  user: 0,
                                  status: 0,
                                );
                              },
                            ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class SkillChip extends StatelessWidget {
  final String skill;

  const SkillChip({required this.skill, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(
        skill,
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
    final String fullUrl = "https://wasla.icanforsoftware.com${file['url']}";
    final Uri fileUri = Uri.parse(Uri.encodeFull(fullUrl));

    return InkWell(
      onTap: () async {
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
                file['url'].split('/').last,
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

void showAddOfferDialog(int projectId) {
  TextEditingController messageController = TextEditingController();
  TextEditingController durationController = TextEditingController();
  TextEditingController amountController = TextEditingController();
  RxDouble finalAmount = 0.0.obs;
  AllDealDetailsController controller = Get.put(AllDealDetailsController());

  Get.dialog(
    Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          // 🔹 يجعل المحتوى قابلًا للتمرير
          child: Padding(
            padding: EdgeInsets.all(15.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  "إضافة عرض",
                  style:
                      TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10.h),

                // 🔹 حقل الرسالة
                TextField(
                  controller: messageController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: "الرسالة",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),

                // 🔹 مدة التنفيذ
                TextField(
                  controller: durationController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "مدة التنفيذ (بالأيام)",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),

                // 🔹 المبلغ المطلوب
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      double amount = double.tryParse(value) ?? 0;
                      finalAmount.value = amount * 0.9; // خصم 10%
                    } else {
                      finalAmount.value = 0.0;
                    }
                  },
                  decoration: InputDecoration(
                    labelText: "المبلغ المطلوب",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
                SizedBox(height: 20.h),

                // 🔹 عرض المبلغ بعد الخصم
                Obx(() => Text(
                      "المبلغ المستحق بعد الخصم: ${finalAmount.value.toStringAsFixed(2)}",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textcolorhome,
                      ),
                    )),
                SizedBox(height: 25.h),

                // 🔹 زرار الإرسال والإلغاء
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Obx(() => ElevatedButton(
                          onPressed: controller.isLoading.value
                              ? null // تعطيل الزر أثناء التحميل
                              : () {
                                  controller.sendOffer(
                                    projectId: projectId,
                                    message: messageController.text,
                                    duration: durationController.text,
                                    amount: amountController.text,
                                    id: controller.projectData['id'],
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondaryColor,
                          ),
                          child: controller.isLoading.value
                              ? Padding(
                                  padding: EdgeInsets.symmetric(vertical: 5.h),
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 3,
                                  ),
                                )
                              : Text("إرسال",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                  )),
                        )),
                    TextButton(
                      onPressed:
                          controller.isLoading.value ? null : () => Get.back(),
                      child: Text("إلغاء",
                          style: TextStyle(
                              color: Colors.red,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
