import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:waslaa/controller/Home/UserProfileController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/widget/Home/SectionTitle.dart';
import 'package:waslaa/view/widget/Home/TextSection.dart';
import 'package:get/get.dart';
import 'package:waslaa/view/widget/Home/skill_chip.dart';

class FreelanceProjctsDetails extends StatelessWidget {
  final Map<String, dynamic> project;
  final UserprofileController profileController =
      Get.put(UserprofileController());

  FreelanceProjctsDetails({Key? key, required this.project}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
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
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Obx(() {
          var updatedProject = profileController.projects.firstWhere(
            (p) => p['id'] == project['id'],
            orElse: () => {},
          );

          return updatedProject.isEmpty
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
                  padding: EdgeInsets.all(20.w),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(15.r),
                          child: project['main_image'] != null &&
                                  project['main_image'].isNotEmpty
                              ? Image.network(
                                  'https://wasla.icanforsoftware.com${project['main_image']}',
                                  height: 200.h,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  height: 200.h,
                                  color: Colors.grey[300],
                                  child: Center(
                                      child: Text('لا توجد صورة رئيسية')),
                                ),
                        ),
                        SizedBox(height: 20.h),
                        SectionTitle(title: 'وصف المشروع'),
                        SizedBox(height: 10.h),
                        TextSection(
                          text: updatedProject['description'] ??
                              'لا يوجد وصف للمشروع',
                        ),
                        SizedBox(height: 20.h),
                        SectionTitle(title: 'تاريخ الإكمال'),
                        SizedBox(height: 10.h),
                        Container(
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
                          child: _buildInfoRow('تاريخ النشر :',
                              updatedProject['date_comletion']),
                        ),
                        SizedBox(height: 20.h),
                        SectionTitle(title: 'صور المشروع'),
                        SizedBox(height: 10.h),
                        _buildProjectImages(updatedProject, context),
                        SizedBox(height: 20.h),
                        SectionTitle(title: 'المهارات المستخدمة'),
                        SizedBox(height: 10.h),
                        _buildSkillsSection(updatedProject),
                        SizedBox(height: 20.h),
                        if (updatedProject['link'] != null)
                          _buildProjectButton(updatedProject['link']),
                      ],
                    ),
                  ),
                );
        }),
      ),
    );
  }

  Widget _buildProjectImages(
      Map<String, dynamic> project, BuildContext context) {
    if (project['files'] != null && project['files'].isNotEmpty) {
      return SizedBox(
        height: 150.h,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: project['files'].length,
          itemBuilder: (context, index) {
            var file = project['files'][index];
            String imageUrl = file['url'] ?? '';

            if (imageUrl.isNotEmpty && !imageUrl.startsWith('http')) {
              imageUrl = 'https://wasla.icanforsoftware.com$imageUrl';
            }

            return GestureDetector(
              onTap: () {
                _openImageGallery(context, project['files'], index);
              },
              child: Padding(
                padding: EdgeInsets.only(right: 10.w),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: Image.network(
                    imageUrl,
                    width: 100.w,
                    height: 100.h,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            );
          },
        ),
      );
    }
    return const Text('لا توجد صور إضافية.');
  }

  void _openImageGallery(
      BuildContext context, List<dynamic> images, int initialIndex) {
    List<String> imageUrls = images.map<String>((file) {
      String url = file['url'] ?? '';
      return url.startsWith('http')
          ? url
          : 'https://wasla.icanforsoftware.com$url';
    }).toList();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          child: PhotoViewGallery.builder(
            itemCount: imageUrls.length,
            builder: (context, index) {
              return PhotoViewGalleryPageOptions(
                imageProvider: NetworkImage(imageUrls[index]),
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 2,
              );
            },
            backgroundDecoration: BoxDecoration(color: Colors.black),
            pageController: PageController(initialPage: initialIndex),
            scrollPhysics: BouncingScrollPhysics(),
          ),
        ),
      ),
    );
  }

  Widget _buildSkillsSection(Map<String, dynamic> project) {
    if (project['skills'] != null && project['skills'].isNotEmpty) {
      return Container(
        width: 500.w,
        padding: EdgeInsets.all(10.0.w),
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
                children: project['skills'].map<Widget>((skill) {
                  String skillName =
                      skill is Map ? skill['name'] ?? '' : skill.toString();
                  return SkillChip(skill: {'name': skillName});
                }).toList(),
              ),
            ),
          ],
        ),
      );
    }
    return Text('لا توجد مهارات لهذا المشروع.');
  }

  Widget _buildProjectButton(String url) {
    return Center(
      child: ElevatedButton(
        onPressed: () async {
          if (await canLaunch(url)) {
            await launch(url);
          } else {
            throw 'Could not launch $url';
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondaryColor,
          foregroundColor: Colors.white,
        ),
        child: Padding(
          padding: EdgeInsets.all(10.w),
          child: Text(
            'عرض المشروع',
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

Widget _buildSkillsCard(UserprofileController controller) {
  return Card(
    elevation: 8,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(25.r),
    ),
    child: Padding(
      padding: EdgeInsets.all(8.0.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            "مهاراتي",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
              color: AppColors.textcolorhome,
            ),
          ),
          SizedBox(height: 15.h),
          Wrap(
            spacing: 10.0.w,
            runSpacing: 10.0.h,
            children:
                controller.Myskills.map((skill) => SkillChip(skill: skill))
                    .toList(),
          ),
        ],
      ),
    ),
  );
}

Widget _buildInfoRow(String label, String value) {
  return Padding(
    padding: EdgeInsets.symmetric(vertical: 7.h),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textcolorhome,
          ),
        ),
        SizedBox(width: 10.w),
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
      ],
    ),
  );
}
