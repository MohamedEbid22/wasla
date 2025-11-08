import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/ProfileOWNPageController.dart';
import 'package:waslaa/core/constant/Colors.dart';

class EditProfilePage extends StatelessWidget {
  EditProfilePage({super.key});

  final ProfileOwnPageController profileController =
      Get.put(ProfileOwnPageController());

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryColor,
        centerTitle: true,
        title: Text(
          "تعديل البيانات",
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildValidatedTextField(
                    label: "الاسم",
                    hint: "اسم المستخدم",
                    controller: profileController.nameController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "الرجاء إدخال الاسم";
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20.h),
                  _buildValidatedTextField(
                    label: "الدولة",
                    hint: "الدولة",
                    controller: profileController.countryController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "الرجاء إدخال الدولة";
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20.h),
                  _buildValidatedTextField(
                    label: "المدينة",
                    hint: "المدينة",
                    controller: profileController.cityController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "الرجاء إدخال المدينة";
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20.h),
                  _buildValidatedTextField(
                    label: "الهاتف",
                    hint: "رقم الهاتف",
                    controller: profileController.phoneController,
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return " الرجاء إدخال رقم الهاتف";
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20.h),
                  _buildValidatedTextField(
                    label: "العنوان",
                    hint: "العنوان",
                    controller: profileController.addressController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return " الرجاء إدخال العنوان";
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20.h),
                  _buildValidatedTextField(
                    label: "العمر",
                    hint: "العمر",
                    controller: profileController.ageController,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "الرجاء إدخال العمر";
                      }
                      if (int.tryParse(value) == null ||
                          int.parse(value) <= 0) {
                        return "الرجاء إدخال عمر صالح";
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20.h),

                  // About Me Field
                  _buildValidatedTextField(
                    label: "نبذة عني",
                    hint: "أدخل نبذة عن نفسك",
                    controller: profileController.introductionController,
                    maxLines: 5, // تعيين عدد الأسطر هنا
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return " الرجاء إدخال أدخل نبذة عن نفسك";
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20.h),
                  Obx(() {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildGenderDropdown(
                          selectedValue: profileController.gender,
                          onChanged: (newValue) {
                            profileController.gender.value = newValue ?? '';
                          },
                        ),
                        if (profileController.gender.value.isEmpty)
                          Padding(
                            padding: EdgeInsets.only(top: 8.h),
                            child: Text(
                              "الرجاء اختيار الجنس",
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
                  Obx(() {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildDropdownWithSearch(
                          label: "التخصص",
                          hint: "اختر تخصصاً",
                          dataList: profileController.specialties,
                          selectedValue: profileController.selectedSpecialty,
                          onChanged: (newValue) async {
                            profileController.selectedSpecialty.value =
                                newValue ?? 'اختر تخصصاً';
                            var selectedSpecialtyId =
                                profileController.specialties.firstWhere(
                              (specialty) =>
                                  specialty['name'] ==
                                  profileController.selectedSpecialty.value,
                              orElse: () => {'id': ''},
                            )['id'];
                            profileController
                                .fetchJobTitles(selectedSpecialtyId.toString());
                            profileController
                                .fetchSkills(selectedSpecialtyId.toString());
                            profileController.selectedSkillsIds.clear();
                          },
                        ),
                        if (profileController.selectedSpecialty.value ==
                            'اختر تخصصاً')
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
                  Obx(() {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildDropdownWithSearch(
                          label: "المسمى الوظيفي",
                          hint: "اختر المسمى الوظيفي",
                          dataList: profileController.jobTitles,
                          selectedValue: profileController.selectedJobTitle,
                          onChanged: (newValue) {
                            profileController.selectedJobTitle.value =
                                newValue ?? 'اختر المسمى الوظيفي';
                          },
                        ),
                        if (profileController.gender.value.isEmpty)
                          Padding(
                            padding: EdgeInsets.only(top: 8.h),
                            child: Text(
                              "الرجاء اختيار المسمى الوظيفي",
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
                            children: profileController.skills.map((skill) {
                              bool isSelected = profileController
                                  .selectedSkillsIds
                                  .contains(skill['id']);
                              return InkWell(
                                onTap: () {
                                  if (isSelected) {
                                    profileController.selectedSkillsIds
                                        .remove(skill['id']);
                                  } else {
                                    profileController.selectedSkillsIds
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
                        if (profileController.selectedSkillsIds.isNotEmpty) ...[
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
                              children:
                                  profileController.selectedSkillsIds.map((id) {
                                final skill = profileController.skills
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
                                    profileController.selectedSkillsIds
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
                              style:
                                  TextStyle(fontSize: 16.sp, color: Colors.red),
                            ),
                          ),
                        ],
                      ],
                    );
                  }),
                  SizedBox(height: 20.h),
                  Center(
                    child: Obx(() => ElevatedButton(
                          onPressed: () {
                            if (_formKey.currentState!.validate() &&
                                profileController.gender.value.isNotEmpty &&
                                profileController.selectedSpecialty.value !=
                                    'اختر تخصصاً' &&
                                profileController
                                    .selectedSkillsIds.isNotEmpty) {
                              profileController.updateUserProfile();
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
                          child: profileController.isLoading.value
                              ? SizedBox(
                                  width: 24.w,
                                  height: 24.h,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Text(
                                  "حفظ التعديلات",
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

  Widget _buildValidatedTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1, // إضافة maxLines كمعامل
    required String? Function(String?) validator,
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
          keyboardType: keyboardType,
          maxLines: maxLines, // تعيين عدد الأسطر
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }
}

Widget buildGenderDropdown({
  required RxString selectedValue,
  required Function(String?) onChanged,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        "الجنس",
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
          color: AppColors.textcolorhome,
        ),
      ),
      SizedBox(height: 10.h),
      Obx(() {
        return DropdownButtonFormField<String>(
          decoration: InputDecoration(
            hintText: "اختر الجنس",
            hintStyle: TextStyle(color: Colors.grey[600]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: AppColors.primaryColor),
            ),
          ),
          value: selectedValue.value.isNotEmpty ? selectedValue.value : null,
          items: [
            DropdownMenuItem<String>(
              value: "female", // قيمة الأنثى
              child: Text("أنثى",
                  style: TextStyle(fontSize: 16.sp, color: Colors.black)),
            ),
            DropdownMenuItem<String>(
              value: "male", // قيمة الذكر
              child: Text("ذكر",
                  style: TextStyle(fontSize: 16.sp, color: Colors.black)),
            ),
          ],
          onChanged: (newValue) {
            onChanged(newValue);
          },
          isExpanded: true,
        );
      }),
    ],
  );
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
