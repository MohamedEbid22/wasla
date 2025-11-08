import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/widget/Home/SectionTitle.dart';
import 'package:waslaa/view/widget/Home/TextSection.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/ProfileOWNPageController.dart';
import 'package:http/http.dart' as http;
import 'package:waslaa/view/widget/Home/skill_chip.dart';

class ProjectProfileDetailsPage extends StatelessWidget {
  final Map<String, dynamic> project;
  final ProfileOwnPageController profileController =
      Get.put(ProfileOwnPageController());

  ProjectProfileDetailsPage({Key? key, required this.project})
      : super(key: key);

  Future<void> deleteImage(String imageId, String token) async {
    final url =
        'https://wasla.icanforsoftware.com/api/delete/project/image/$imageId?api_password=AHMED\$2024';
    try {
      final response = await http
          .get(Uri.parse(url), headers: {'Authorization': 'Bearer $token'});
      if (response.statusCode == 201) {
        print('Image deleted');
        await profileController.fetchUserProfile();
      } else {
        print('Failed to delete image. Status: ${response.statusCode}');
        print('Response: ${response.body}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> deleteProject(String projectId, String token) async {
    final url =
        'https://wasla.icanforsoftware.com/api/delete/project/$projectId?api_password=AHMED\$2024';
    try {
      final response = await http
          .get(Uri.parse(url), headers: {'Authorization': 'Bearer $token'});
      if (response.statusCode == 201) {
        print('Project deleted');
        await profileController.fetchUserProfile();
        Get.back();
      } else {
        print('Failed to delete project. Status: ${response.statusCode}');
        print('Response: ${response.body}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
        title: Text('تفاصيل المشروع',
            style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: () =>
                Get.toNamed('/EditProjectPage', arguments: project),
            icon: Icon(Icons.edit, color: Colors.white, size: 24.sp),
          ),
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
                  content: Text('هل ترغب في حذف هذا المشروع؟',
                      textAlign: TextAlign.end,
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
                      onPressed: () {
                        deleteProject(project['id'].toString(),
                            profileController.token.toString());
                        Get.back();
                      },
                      child: Text('حذف',
                          style: TextStyle(
                              color: AppColors.secondaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 15.sp)),
                    ),
                  ],
                ),
              );
            },
            icon: Icon(Icons.delete, color: Colors.white, size: 24.sp),
          ),
        ],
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
                  child: SpinKitFadingCircle(
                      color: AppColors.primaryColor, size: 50.sp))
              : Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(15.r),
                          child: project['main i_mage'] != null &&
                                  project['main i_mage'].isNotEmpty
                              ? Image.network(
                                  'https://wasla.icanforsoftware.com${project['main i_mage']}',
                                  height: 200.h,
                                  fit: BoxFit.cover)
                              : Container(
                                  height: 200.h,
                                  color: Colors.grey[300],
                                  child: Center(
                                      child: Text('لا توجد صورة رئيسية'))),
                        ),
                        SizedBox(height: 20.h),
                        const SectionTitle(title: 'وصف المشروع'),
                        SizedBox(height: 10.h),
                        TextSection(
                            text: updatedProject['description'] ??
                                'لا يوجد وصف للمشروع'),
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
                                    offset: Offset(0, 4))
                              ]),
                          child: _buildInfoRow('تاريخ النشر :',
                              updatedProject['date_comletion']),
                        ),
                        SizedBox(height: 20.h),
                        const SectionTitle(title: 'صور المشروع'),
                        SizedBox(height: 20.h),
                        updatedProject['files'] != null &&
                                updatedProject['files'].isNotEmpty
                            ? SizedBox(
                                height: 120.h,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: updatedProject['files'].length,
                                  itemBuilder: (context, index) {
                                    var file = updatedProject['files'][index];
                                    String imageUrl = file['url'] ?? '';
                                    String imageId =
                                        file['id']?.toString() ?? '';

                                    if (imageUrl.isNotEmpty &&
                                        !imageUrl.startsWith('http')) {
                                      imageUrl =
                                          'https://wasla.icanforsoftware.com$imageUrl';
                                    }

                                    return Padding(
                                      padding: EdgeInsets.only(right: 10.w),
                                      child: Stack(
                                        children: [
                                          GestureDetector(
                                            onTap: () {
                                              _openImageGallery(
                                                  context,
                                                  updatedProject['files'],
                                                  index);
                                            },
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(10.r),
                                              child: Image.network(imageUrl,
                                                  width: 100.w,
                                                  height: 100.h,
                                                  fit: BoxFit.cover),
                                            ),
                                          ),
                                          Positioned(
                                            top: 5.h,
                                            right: 5.w,
                                            child: GestureDetector(
                                              onTap: () {
                                                deleteImage(
                                                    imageId,
                                                    profileController.token
                                                        .toString());
                                              },
                                              child: Icon(Icons.delete,
                                                  color: Colors.red,
                                                  size: 20.sp),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              )
                            : Text('لا توجد صور إضافية.'),
                        SizedBox(height: 10.h),
                        const SectionTitle(title: 'المهارات المستخدمة'),
                        SizedBox(height: 10.h),
                        if (project['skills'] != null &&
                            project['skills'].isNotEmpty) ...[
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(10.w),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20.r),
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 8,
                                      offset: Offset(0, 4))
                                ]),
                            child: Center(
                              child: Wrap(
                                spacing: 10.0.w,
                                runSpacing: 10.0.h,
                                children:
                                    project['skills'].map<Widget>((skill) {
                                  String skillName = skill is Map
                                      ? skill['name'] ?? ''
                                      : skill.toString();
                                  return SkillChip(skill: {'name': skillName});
                                }).toList(),
                              ),
                            ),
                          ),
                          SizedBox(height: 20.h),
                          if (updatedProject['link'] != null) ...[
                            Center(
                              child: ElevatedButton(
                                onPressed: () async {
                                  final url = updatedProject['link'];
                                  if (await canLaunch(url)) {
                                    await launch(url);
                                  } else {
                                    throw 'Could not launch $url';
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.secondaryColor,
                                    foregroundColor: Colors.white),
                                child: Padding(
                                  padding: EdgeInsets.all(9.w),
                                  child: Text('عرض المشروع',
                                      style: TextStyle(
                                          fontFamily: 'Tajawal',
                                          fontSize: 17.sp,
                                          fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                );
        }),
      ),
    );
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

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 7.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textcolorhome)),
          SizedBox(width: 10.w),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(value,
                style: TextStyle(fontSize: 15.sp, color: AppColors.textcolor)),
          ),
        ],
      ),
    );
  }
}
