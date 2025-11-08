import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Auth/SignupController.dart';
import 'package:waslaa/core/constant/Colors.dart';

class SpecialtyDropdown extends StatelessWidget {
  const SpecialtyDropdown({super.key, required this.controller});
  final SignupController controller;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          color: Colors.white,
          border: Border.all(color: AppColors.primaryColor, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // حقل البحث عن التخصص مع أيقونة البحث
            TextField(
              controller: controller.searchController,
              decoration: InputDecoration(
                hintText: 'ابحث عن تخصص',
                hintStyle: TextStyle(color: Colors.grey[600]),
                prefixIcon: Icon(Icons.search, color: AppColors.secondaryColor),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: AppColors.primaryColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: AppColors.secondaryColor),
                ),
              ),
              onChanged: (value) {
                controller.searchTerm.value = value;
              },
            ),
            SizedBox(height: 16.h),
            // القائمة المنسدلة للتخصصات
            Obx(() {
              var filteredSpecialties = controller.specialties
                  .where((specialty) => specialty['name']
                      .toLowerCase()
                      .contains(controller.searchTerm.value.toLowerCase()))
                  .toList();

              return DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  hintText: "اختر تخصصاً",
                  hintStyle: TextStyle(color: Colors.grey[600]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: AppColors.primaryColor),
                  ),
                ),
                value: controller.selectedSpecialty.value.isNotEmpty &&
                        controller.selectedSpecialty.value != 'اختر تخصصك'
                    ? controller.selectedSpecialty.value
                    : null,
                items: filteredSpecialties.isNotEmpty
                    ? filteredSpecialties.map((specialty) {
                        return DropdownMenuItem<String>(
                          value: specialty['name'],
                          child: Text(
                            specialty['name'],
                            style:
                                TextStyle(fontSize: 16.sp, color: Colors.black),
                          ),
                        );
                      }).toList()
                    : [
                        const DropdownMenuItem<String>(
                          enabled: false,
                          child: Text('لا توجد تخصصات مطابقة'),
                        ),
                      ],
                onChanged: (newValue) {
                  controller.selectedSpecialty.value = newValue ?? 'اختر تخصصك';

                  // استدعاء fetchJobTitles لجلب المسميات الوظيفية عند اختيار التخصص
                  var specialty = controller.specialties.firstWhere(
                    (element) =>
                        element['name'] == controller.selectedSpecialty.value,
                    orElse: () => {},
                  );

                  if (specialty.isNotEmpty) {
                    String specializationId = specialty['id'].toString();
                    controller.fetchJobTitles(specializationId);
                  }
                },
                isExpanded: true,
              );
            }),
            SizedBox(height: 16.h),
            // القائمة المنسدلة للمسميات الوظيفية
            Obx(() {
              var filteredJobTitles = controller.jobTitles
                  .where((jobTitle) => jobTitle['name']!.toLowerCase().contains(
                      controller.searchTermJobTitle.value.toLowerCase()))
                  .toList();

              return DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  hintText: "اختر مسمى وظيفياً",
                  hintStyle: TextStyle(color: Colors.grey[600]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: AppColors.primaryColor),
                  ),
                ),
                value: controller.selectedJobTitle.value.isNotEmpty &&
                        controller.selectedJobTitle.value !=
                            'اختر المسمى الوظيفي'
                    ? controller.selectedJobTitle.value
                    : null,
                items: filteredJobTitles.isNotEmpty
                    ? filteredJobTitles.map((jobTitle) {
                        return DropdownMenuItem<String>(
                          value: jobTitle['id'].toString(),
                          child: Text(
                            jobTitle['name']!,
                            style:
                                TextStyle(fontSize: 16.sp, color: Colors.black),
                          ),
                        );
                      }).toList()
                    : [
                        const DropdownMenuItem<String>(
                          enabled: false,
                          child: Text('لا توجد مسميات وظيفية مطابقة'),
                        ),
                      ],
                onChanged: (newValue) {
                  controller.selectedJobTitle.value =
                      newValue ?? 'اختر المسمى الوظيفي';
                },
                isExpanded: true,
              );
            }),
          ],
        ),
      ),
    );
  }
}
