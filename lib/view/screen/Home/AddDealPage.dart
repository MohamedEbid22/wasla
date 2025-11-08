import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waslaa/controller/Home/AddDealPageController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/core/function/showSnackbar.dart';

class AddDealPage extends StatelessWidget {
  const AddDealPage({super.key});

  @override
  Widget build(BuildContext context) {
    AddDealPageController controller = Get.put(AddDealPageController());
    final List<int> budgetStartOptions =
        List.generate(100, (index) => 50 + (index * 25));
    RxList<int> budgetEndOptions = <int>[].obs;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'إضافة مشروع',
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: IconThemeData(color: Colors.white),

        backgroundColor: AppColors.primaryColor, // لون التطبيق الأساسي
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Form(
          key: controller.formKey,
          child: Padding(
            padding: EdgeInsets.only(
                right: 16.w, left: 16.w, bottom: 2.h, top: 10.h),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Project Title
                  Text(
                    'عنوان المشروع *',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textcolorhome,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  TextFormField(
                    textDirection: TextDirection.rtl,
                    onChanged: (value) => controller.projectTitle.value = value,
                    validator: controller.validateTitle,
                    decoration: InputDecoration(
                      hintText: 'أضف عنوانًا يصف المشروع بشكل دقيق',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: 12.w, vertical: 10.h),
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Specialization

                  Obx(() {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildDropdownWithSearch(
                          label: "التخصص",
                          hint: "اختر تخصصاً",
                          dataList: controller.specialties,
                          selectedValue: controller.selectedSpecialty,
                          onChanged: (newValue) async {
                            controller.selectedSpecialty.value =
                                newValue ?? 'اختر تخصصاً';
                            var selectedSpecialtyId =
                                controller.specialties.firstWhere(
                              (specialty) =>
                                  specialty['name'] ==
                                  controller.selectedSpecialty.value,
                              orElse: () => {'id': ''},
                            )['id'];

                            controller
                                .fetchSkills(selectedSpecialtyId.toString());
                            controller.selectedSkillsIds.clear();
                          },
                        ),
                        if (controller.selectedSpecialty.value == 'اختر تخصصاً')
                          Padding(
                            padding: EdgeInsets.only(top: 8.h),
                            child: Text(
                              "الرجاء اختيار التخصص",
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

                  // Project Description
                  Text(
                    'وصف المشروع *',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textcolorhome,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  TextFormField(
                    textDirection: TextDirection.rtl,
                    maxLines: 5,
                    onChanged: (value) =>
                        controller.projectDescription.value = value,
                    validator: controller.validateDescription,
                    decoration: InputDecoration(
                      hintText:
                          'أدخل وصفًا مفصلًا لمشروعك وأرفق أمثلة إذا أمكن',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: 12.w, vertical: 10.h),
                    ),
                  ),

                  SizedBox(height: 20.h),
                  // File Upload Section
                  Text(
                    'رفع ملفات (حد أقصى ٤ ملفات)*',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textcolorhome,
                    ),
                  ),
                  SizedBox(height: 8.h),

                  Obx(
                    () => Center(
                      child: Wrap(
                        spacing: 10.w,
                        children: [
                          ...controller.selectedFiles.map((file) => Stack(
                                alignment: Alignment.topRight,
                                children: [
                                  Container(
                                    width: 500.w,
                                    height: 80.h,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10.r),
                                      border: Border.all(color: Colors.grey),
                                    ),
                                    child: Center(
                                      child: Text(
                                        file.name,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 12.sp),
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => controller.removeFile(file),
                                    child:
                                        Icon(Icons.cancel, color: Colors.red),
                                  ),
                                ],
                              )),
                          if (controller.selectedFiles.length < 4)
                            GestureDetector(
                              onTap: controller.pickFiles,
                              child: Container(
                                width: 500.w,
                                height: 80.h,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10.r),
                                  border: Border.all(color: Colors.grey),
                                ),
                                child: Icon(Icons.add, color: Colors.grey),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Expected Budget
                  Text(
                    'الميزانية المتوقعة *',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textcolorhome,
                    ),
                  ),
                  SizedBox(height: 8.h),

// Row to place the two dropdowns side by side
                  Row(
                    children: [
                      // Dropdown for Minimum Budget
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          items: budgetStartOptions
                              .map((budget) => DropdownMenuItem(
                                    value: budget,
                                    child: Text('\$ $budget'),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              controller.budgetMin!.value = value;
                              budgetEndOptions.value = budgetStartOptions
                                  .where((element) => element > value)
                                  .toList();
                              controller.budgetMax!.value = 0;
                            }
                          },
                          validator: (value) =>
                              value == null ? 'اختر الميزانية الدنيا' : null,
                          decoration: InputDecoration(
                            hintText: 'من',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12.w, vertical: 10.h),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w), // Space between the dropdowns

                      // Dropdown for Maximum Budget
                      Expanded(
                        child: Obx(
                          () => DropdownButtonFormField<int>(
                            items: budgetEndOptions
                                .map((budget) => DropdownMenuItem(
                                      value: budget,
                                      child: Text('\$ $budget'),
                                    ))
                                .toList(),
                            onChanged: (value) =>
                                controller.budgetMax!.value = value!,
                            validator: (value) =>
                                value == null ? 'اختر الميزانية العليا' : null,
                            decoration: InputDecoration(
                              hintText: 'إلى',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12.w, vertical: 10.h),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 30.h),

                  // Expected Delivery Time
                  Text(
                    'المدة المتوقعة للتسليم *',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textcolorhome,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  TextFormField(
                    textDirection: TextDirection.rtl,
                    keyboardType: TextInputType.number,
                    onChanged: (value) => controller.deliveryTime.value = value,
                    validator: controller.validateDeliveryTime,
                    decoration: InputDecoration(
                      hintText: 'أدخل عدد الأيام',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: 12.w, vertical: 10.h),
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Required Skills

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
                              bool isSelected = controller.selectedSkillsIds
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
                                    borderRadius: BorderRadius.circular(12),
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
                        if (controller.selectedSkillsIds.isNotEmpty) ...[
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
                                  color: AppColors.primaryColor, width: 2),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      AppColors.primaryColor.withOpacity(0.2),
                                  blurRadius: 6,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Wrap(
                              spacing: 8.0,
                              runSpacing: 8.0,
                              children: controller.selectedSkillsIds.map((id) {
                                final skill = controller.skills
                                    .firstWhere((skill) => skill['id'] == id);
                                return Chip(
                                  label: Text(
                                    skill['name'],
                                    style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  backgroundColor:
                                      AppColors.primaryColor.withOpacity(0.9),
                                  labelStyle: TextStyle(color: Colors.white),
                                  deleteIcon:
                                      Icon(Icons.close, color: Colors.white),
                                  onDeleted: () {
                                    controller.selectedSkillsIds.remove(id);
                                  },
                                );
                              }).toList(),
                            ),
                          ),
                        ] else ...[
                          Center(
                            child: Text(
                              "لم تقم باختيار أي مهارات بعد.",
                              style:
                                  TextStyle(fontSize: 16.sp, color: Colors.red),
                            ),
                          ),
                        ],
                      ],
                    );
                  }),
                  SizedBox(height: 20.h),
                  SizedBox(height: 30.h),

                  // Publish Button
                  Center(
                    child: Obx(() => ElevatedButton(
                          onPressed: controller.isLoading.value
                              ? null
                              : () async {
                                  if (controller.typeuser == 0) {
                                    showSnackbar(
                                        "خطأ", "يجب عليك تسجيل الدخول أولا");
                                    Get.toNamed("/LoginScreen");
                                  } else {
                                    controller.submitForm(context);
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
                          child: controller.isLoading.value
                              ? CircularProgressIndicator(color: Colors.white)
                              : Text(
                                  'نشر المشروع',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        )),
                  ),
                  SizedBox(height: 30.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget buildDropdownWithSearch({
  required String label,
  required String hint,
  required RxList<Map<String, dynamic>> dataList, // قائمة العناصر المصدر
  required RxString selectedValue, // القيمة المختارة
  required Function(String?) onChanged, // الدالة عند تغيير القيمة
}) {
  return Directionality(
    textDirection: TextDirection.rtl,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // اسم الحقل
        Text(
          label,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textcolorhome,
          ),
        ),
        SizedBox(height: 10.h),
        // القائمة المنسدلة فقط
        Obx(() {
          // Check if the selected value exists in the data list; if not, set it to null
          String? value = selectedValue.value.isNotEmpty &&
                  dataList.any((item) => item['name'] == selectedValue.value)
              ? selectedValue.value
              : null;

          return DropdownButtonFormField<String>(
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey[600]),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: AppColors.primaryColor),
              ),
            ),
            value: value,
            items: dataList.isNotEmpty
                ? dataList.map((item) {
                    return DropdownMenuItem<String>(
                      value: item['name'], // Make sure this is unique
                      child: Text(
                        item['name'], // Text displayed for the item
                        style: TextStyle(fontSize: 16.sp, color: Colors.black),
                      ),
                    );
                  }).toList()
                : [
                    const DropdownMenuItem<String>(
                      enabled: false,
                      child: Text('لا توجد عناصر مطابقة'),
                    ),
                  ],
            onChanged: (newValue) {
              onChanged(newValue);
            },
            isExpanded: true,
          );
        }),
      ],
    ),
  );
}
