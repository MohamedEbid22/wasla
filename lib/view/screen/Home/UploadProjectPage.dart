import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/ProjectUploadController.dart';
import 'package:waslaa/core/class/handlingdataview.dart';
import 'package:waslaa/core/constant/Colors.dart';

class UploadProjectPage extends StatelessWidget {
  UploadProjectPage({super.key});

  final _formKey = GlobalKey<FormState>();
  final ProjectUploadController controller = Get.put(ProjectUploadController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: AppColors.primaryColor,
          centerTitle: true,
          title: Text(
            "رفع مشروع جديد",
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
        body: Obx(() => HandlingDataView(
              statusRequest: controller.statusRequest.value,
              widget: Directionality(
                textDirection: TextDirection.rtl,
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Project Title
                          _buildValidatedTextField(
                            label: "عنوان المشروع",
                            hint: "أدخل عنوان المشروع",
                            controller: controller.titleController,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "الرجاء إدخال عنوان المشروع";
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 20.h),

                          // Main Image
                          Text(
                            "الصورة الأساسية للمشروع",
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textcolorhome,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Obx(() {
                            return GestureDetector(
                              onTap: controller.pickMainImage,
                              child: Container(
                                height: 150.h,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: controller.mainImage.value != null
                                    ? Image.file(
                                        controller.mainImage.value!,
                                        fit: BoxFit.cover,
                                      )
                                    : Center(
                                        child: Text(
                                          "اضغط لاختيار الصورة الأساسية",
                                          style: TextStyle(
                                            fontSize: 16.sp,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ),
                              ),
                            );
                          }),

                          SizedBox(height: 20.h),

                          // Project Description
                          _buildValidatedTextField(
                            label: "وصف المشروع",
                            hint: "أدخل وصف المشروع",
                            controller: controller.descriptionController,
                            maxLines: 5,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "الرجاء إدخال وصف المشروع";
                              } else if (value.length < 255) {
                                return "يجب أن يكون الوصف على الأقل 255 حرفًا.";
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 20.h),

                          // Project Date
                          Text(
                            "تاريخ المشروع",
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textcolorhome,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Obx(() {
                            return GestureDetector(
                              onTap: controller.pickDate,
                              child: Container(
                                width: 500.w,
                                padding: EdgeInsets.symmetric(
                                    vertical: 12.h, horizontal: 16.w),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Text(
                                  controller.selectedDate.value != null
                                      ? "${controller.selectedDate.value!.day}/${controller.selectedDate.value!.month}/${controller.selectedDate.value!.year}"
                                      : "اضغط لاختيار التاريخ",
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ),
                            );
                          }),
                          SizedBox(height: 20.h),

                          // Additional Images
                          Text(
                            "صور إضافية للمشروع (حتى ٨ صور)",
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textcolorhome,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Obx(() {
                            return GestureDetector(
                              onTap: controller.pickAdditionalImages,
                              child: Container(
                                height: 150.h,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: controller.additionalImages.isNotEmpty
                                    ? ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        itemCount:
                                            controller.additionalImages.length,
                                        itemBuilder: (context, index) {
                                          return Padding(
                                            padding: EdgeInsets.all(8.w),
                                            child: Image.file(
                                              controller
                                                  .additionalImages[index],
                                              fit: BoxFit.cover,
                                              width: 100.w,
                                            ),
                                          );
                                        },
                                      )
                                    : Center(
                                        child: Text(
                                          "اضغط لاختيار صور إضافية",
                                          style: TextStyle(
                                            fontSize: 16.sp,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ),
                              ),
                            );
                          }),
                          SizedBox(height: 20.h),
                          _buildValidatedTextField(
                            label: "رابط المشروع",
                            hint: "أدخل رابط المشروع",
                            controller: controller.linkController,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "الرجاء إدخال رابط المشروع";
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 20.h),

                          // Skills Selection
                          Obx(() {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // عنوان المهارات
                                Text(
                                  "اختر المهارات المناسبة *",
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textcolorhome,
                                  ),
                                ),
                                SizedBox(height: 10.h),

                                // عرض المهارات المتاحة بشكل أكثر احترافية
                                Center(
                                  child: Wrap(
                                    spacing: 8.0,
                                    runSpacing: 8.0,
                                    children: controller.skills.map((skill) {
                                      bool isSelected = controller
                                          .selectedSkillsIds
                                          .contains(skill['id']);
                                      return InkWell(
                                        onTap: () {
                                          if (isSelected) {
                                            controller.selectedSkillsIds
                                                .remove(skill['id']);
                                          } else {
                                            controller.selectedSkillsIds
                                                .add(skill['id']);
                                          }
                                        },
                                        borderRadius: BorderRadius.circular(12),
                                        child: AnimatedContainer(
                                          duration: Duration(milliseconds: 300),
                                          padding: EdgeInsets.symmetric(
                                              vertical: 10.h, horizontal: 15.w),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? AppColors.primaryColor
                                                : Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: isSelected
                                                  ? AppColors.primaryColor
                                                  : Colors.grey[400]!,
                                              width: 2,
                                            ),
                                            boxShadow: [
                                              if (isSelected)
                                                BoxShadow(
                                                  color: AppColors.primaryColor
                                                      .withOpacity(0.3),
                                                  blurRadius: 8,
                                                  spreadRadius: 2,
                                                ),
                                            ],
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                isSelected
                                                    ? Icons.check_circle
                                                    : Icons.add_circle_outline,
                                                color: isSelected
                                                    ? Colors.white
                                                    : AppColors.primaryColor,
                                              ),
                                              SizedBox(width: 6.w),
                                              Text(
                                                skill['name'],
                                                style: TextStyle(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.bold,
                                                  color: isSelected
                                                      ? Colors.white
                                                      : AppColors.textcolorhome,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),

                                SizedBox(height: 15.h),

                                // عرض المهارات المختارة في صندوق أكثر احترافية
                                if (controller
                                    .selectedSkillsIds.isNotEmpty) ...[
                                  Text(
                                    "المهارات المختارة:",
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textcolorhome,
                                    ),
                                  ),
                                  SizedBox(height: 10.h),
                                  Container(
                                    alignment: Alignment.center,
                                    width: double.infinity,
                                    padding: EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(
                                          color: AppColors.primaryColor,
                                          width: 2),
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primaryColor
                                              .withOpacity(0.2),
                                          blurRadius: 6,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                    child: Wrap(
                                      spacing: 8.0,
                                      runSpacing: 8.0,
                                      children: controller.selectedSkillsIds
                                          .map((id) {
                                        final skill = controller.skills
                                            .firstWhere(
                                                (skill) => skill['id'] == id);
                                        return Chip(
                                          label: Text(
                                            skill['name'],
                                            style: TextStyle(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.bold),
                                          ),
                                          backgroundColor: AppColors
                                              .primaryColor
                                              .withOpacity(0.9),
                                          labelStyle:
                                              TextStyle(color: Colors.white),
                                          deleteIcon: Icon(Icons.close,
                                              color: Colors.white),
                                          onDeleted: () {
                                            controller.selectedSkillsIds
                                                .remove(id);
                                          },
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ] else ...[
                                  Center(
                                    child: Text(
                                      "لم تقم باختيار أي مهارات بعد.",
                                      style: TextStyle(
                                          fontSize: 16.sp, color: Colors.red),
                                    ),
                                  ),
                                ],
                              ],
                            );
                          }),
                          SizedBox(height: 40.h),

                          Center(
                              child: ElevatedButton(
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                controller.submitProject();
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.secondaryColor,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 40.w, vertical: 12.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25.r),
                              ),
                            ),
                            child: Text(
                              "رفع المشروع",
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          )),

                          SizedBox(height: 30.h),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )));
  }

  Widget _buildValidatedTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textcolorhome,
          ),
        ),
        SizedBox(height: 10.h),
        TextFormField(
          controller: controller,
          validator: validator,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            contentPadding:
                EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
          ),
        ),
      ],
    );
  }
}
