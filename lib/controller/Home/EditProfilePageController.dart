import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditProfileController extends GetxController {
  // الحقول النصية
  final nameController = TextEditingController();
  final locationController = TextEditingController();
  final bioController = TextEditingController();

  // نوع المستخدم
  RxString userType = 'طالب خدمة'.obs;

  // قائمة المهارات
  RxList<String> skills = <String>[].obs;

  // التحقق من المدخلات
  bool validateInputs() {
    if (nameController.text.trim().isEmpty) {
      Get.snackbar("خطأ", "يرجى إدخال الاسم");
      return false;
    }
    if (locationController.text.trim().isEmpty) {
      Get.snackbar("خطأ", "يرجى إدخال الموقع");
      return false;
    }
    if (bioController.text.trim().isEmpty) {
      Get.snackbar("خطأ", "يرجى إدخال نبذة عنك");
      return false;
    }
    return true;
  }

  // إضافة مهارة
  void addSkill(String skill) {
    if (skill.trim().isEmpty) {
      Get.snackbar("خطأ", "يرجى إدخال اسم المهارة");
    } else if (skills.contains(skill.trim())) {
      Get.snackbar("خطأ", "المهارة مضافة مسبقًا");
    } else {
      skills.add(skill.trim());
      Get.snackbar("تم", "تمت إضافة المهارة بنجاح");
    }
  }

  // حذف مهارة
  void removeSkill(int index) {
    skills.removeAt(index);
    Get.snackbar("تم", "تمت إزالة المهارة");
  }
}
