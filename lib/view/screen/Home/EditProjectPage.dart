import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/EditProjectController.dart';
import 'package:waslaa/core/class/handlingdataview.dart';
import 'package:waslaa/core/constant/Colors.dart';

class EditProjectPage extends StatelessWidget {
  final EditProjectController controller = Get.put(EditProjectController());
  final Map<String, dynamic> project = Get.arguments;

  EditProjectPage({super.key});

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: AppColors.primaryColor,
          centerTitle: true,
          title: Text(
            "تعديل المشروع",
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
        body: Padding(
          padding: EdgeInsets.all(16.w),
          child: Form(
            key: _formKey,
            child: Obx(
              () => HandlingDataView(
                statusRequest: controller.statusRequest.value,
                widget: SingleChildScrollView(
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Project Title
                        _buildValidatedTextField(
                          label: "عنوان المشروع",
                          hint: "أدخل عنوان المشروع",
                          controller: controller.titleController,
                          validator: (value) => value == null || value.isEmpty
                              ? "الرجاء إدخال عنوان المشروع"
                              : null,
                        ),
                        SizedBox(height: 20.h),

                        // Main Image Validation
                        Text(
                          "الصورة الأساسية للمشروع",
                          style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textcolorhome),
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
                                  ? Image.file(controller.mainImage.value!,
                                      fit: BoxFit.cover)
                                  : Center(
                                      child: Text(
                                        "اضغط لتغيير الصورة الأساسية",
                                        style: TextStyle(
                                            fontSize: 16.sp,
                                            color: Colors.grey[600]),
                                      ),
                                    ),
                            ),
                          );
                        }),
                        Obx(() => controller.mainImage.value == null
                            ? _buildErrorText("يجب اختيار صورة أساسية")
                            : SizedBox.shrink()),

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

                        // Project Date Validation
                        Text(
                          "تاريخ المشروع",
                          style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textcolorhome),
                        ),
                        SizedBox(height: 10.h),
                        Obx(() {
                          return GestureDetector(
                            onTap: () async {
                              await controller.pickDate(context);
                            },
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
                                    : "اضغط لتغيير التاريخ",
                                style: TextStyle(
                                    fontSize: 16.sp, color: Colors.grey[600]),
                              ),
                            ),
                          );
                        }),
                        Obx(() => controller.selectedDate.value == null
                            ? _buildErrorText("يجب اختيار تاريخ المشروع")
                            : SizedBox.shrink()),

                        SizedBox(height: 20.h),

                        // Additional Images Validation
                        Text(
                          "صور إضافية للمشروع",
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
                                          child: Stack(
                                            children: [
                                              Image.file(
                                                controller
                                                    .additionalImages[index],
                                                fit: BoxFit.cover,
                                                width: 100.w,
                                              ),
                                              Positioned(
                                                top: 5.h,
                                                right: 5.w,
                                                child: GestureDetector(
                                                  onTap: () {
                                                    controller.additionalImages
                                                        .removeAt(index);
                                                  },
                                                  child: Icon(
                                                    Icons.delete,
                                                    color: Colors.red,
                                                    size: 20.sp,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    )
                                  : (controller.project['files'] != null &&
                                          controller
                                              .project['files'].isNotEmpty)
                                      ? ListView.builder(
                                          scrollDirection: Axis.horizontal,
                                          itemCount: controller
                                              .project['files'].length,
                                          itemBuilder: (context, index) {
                                            final imageUrl =
                                                "https://wasla.icanforsoftware.com${controller.project['files'][index]['url']}";
                                            return Padding(
                                              padding: EdgeInsets.all(8.w),
                                              child: Stack(
                                                children: [
                                                  Image.network(
                                                    imageUrl,
                                                    fit: BoxFit.fitWidth,
                                                    width: 100.w,
                                                    errorBuilder: (context,
                                                        error, stackTrace) {
                                                      return Center(
                                                        child: Text(
                                                          "خطأ في تحميل الصورة",
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.red),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                  Positioned(
                                                    top: 5.h,
                                                    right: 5.w,
                                                    child: GestureDetector(
                                                      onTap: () async {
                                                        // حذف الصورة من الخادم
                                                        String imageId =
                                                            controller.project[
                                                                    'files']
                                                                    [index]
                                                                    ['id']
                                                                .toString();
                                                        String token =
                                                            controller
                                                                .token.value;

                                                        // حذف الصورة من الخادم
                                                        await controller
                                                            .deleteImage(
                                                                imageId, token);

                                                        // حذف الصورة من القائمة المحلية بعد الحذف من الخادم
                                                        controller
                                                            .project['files']
                                                            .removeAt(index);

                                                        // تحديث الصفحة بالكامل
                                                        Get.forceAppUpdate(); // هذا سيؤدي إلى تحديث الصفحة بالكامل
                                                      },
                                                      child: Icon(
                                                        Icons.delete,
                                                        color: Colors.red,
                                                        size: 20.sp,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        )
                                      : Center(
                                          child: Text(
                                            "اضغط لتغيير الصور الإضافية",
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
// Project Link
                        _buildValidatedTextField(
                          label: "رابط المشروع",
                          hint: "أدخل رابط المشروع",
                          controller: controller.linkController
                            ..text = project['link'] ?? '',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "الرجاء إدخال رابط المشروع";
                            }

                            // تحقق من صحة تنسيق الرابط باستخدام RegExp
                            String urlPattern =
                                r'^(https?:\/\/)?([a-zA-Z0-9-]+\.)+[a-zA-Z]{2,6}(:[0-9]{1,5})?(\/.*)?$';
                            if (!RegExp(urlPattern).hasMatch(value)) {
                              return "الرجاء إدخال رابط صحيح";
                            }

                            // تحقق مما إذا كان الرابط يمكن فتحه فعليًا
                            Uri uri = Uri.parse(value);
                            if (!uri.isAbsolute) {
                              return "الرابط غير صالح";
                            }

                            return null;
                          },
                        ),

                        SizedBox(height: 20.h),

                        // Skills Validation
                        Text(
                          "اختر مهاراتك",
                          style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textcolorhome),
                        ),
                        SizedBox(height: 10.h),

                        Obx(() {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8.0,
                                children: controller.skills.map((skill) {
                                  return ActionChip(
                                    label: Text(
                                      skill['name'],
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    onPressed: () {
                                      if (controller.selectedSkillsIds
                                          .contains(skill['id'])) {
                                        controller.selectedSkillsIds
                                            .remove(skill['id']);
                                      } else {
                                        controller.selectedSkillsIds
                                            .add(skill['id']);
                                      }
                                    },
                                    backgroundColor: controller
                                            .selectedSkillsIds
                                            .contains(skill['id'])
                                        ? AppColors.primaryColor
                                        : Colors.grey[300],
                                    labelStyle: TextStyle(
                                      color: controller.selectedSkillsIds
                                              .contains(skill['id'])
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  );
                                }).toList(),
                              ),
                              if (controller.selectedSkillsIds.isEmpty)
                                Padding(
                                  padding: EdgeInsets.only(top: 8.h),
                                  child: Text(
                                    "الرجاء اختيار مهارة واحدة على الأقل",
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: Colors.red,
                                    ),
                                  ),
                                ),
                            ],
                          );
                        }),
                        SizedBox(height: 20.h),
                        Text(
                          "مهاراتي المختارة:",
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textcolorhome,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Obx(() {
                          return controller.selectedSkillsIds.isNotEmpty
                              ? Container(
                                  width: 500.w,
                                  padding: EdgeInsets.all(8.0),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: AppColors.primaryColor),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Wrap(
                                    spacing: 8.0,
                                    children:
                                        controller.selectedSkillsIds.map((id) {
                                      // جلب اسم المهارة من قائمة المهارات باستخدام id
                                      final skill =
                                          controller.skills.firstWhere(
                                        (skill) => skill['id'] == id,
                                        orElse: () => {
                                          'name': 'غير مسجل'
                                        }, // قيمة افتراضية
                                      );
                                      return Chip(
                                        label: Text(skill['name']),
                                        onDeleted: () {
                                          controller.selectedSkillsIds
                                              .remove(id);
                                        },
                                      );
                                    }).toList(),
                                  ),
                                )
                              : Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 10.0),
                                  child: Center(
                                    child: Text(
                                      "لا توجد مهارات مختارة",
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        color: const Color.fromARGB(
                                            255, 248, 100, 90),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                );
                        }),

                        SizedBox(height: 20.h),

                        // Submit Button with Validation
                        Center(
                          child: ElevatedButton(
                            onPressed: () async {
                              if (_formKey.currentState!.validate() &&
                                  controller.mainImage.value != null &&
                                  controller.selectedDate.value != null &&
                                  controller.selectedSkillsIds.isNotEmpty) {
                                await controller
                                    .saveProject(project['id'].toString());
                                Navigator.pop(context, controller.project);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryColor,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 40.w, vertical: 11.h),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25.r)),
                            ),
                            child: Text(
                              "حفظ التعديلات",
                              style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ));
  }

  Widget _buildErrorText(String message) {
    return Padding(
      padding: EdgeInsets.only(top: 8.h),
      child:
          Text(message, style: TextStyle(fontSize: 14.sp, color: Colors.red)),
    );
  }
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
