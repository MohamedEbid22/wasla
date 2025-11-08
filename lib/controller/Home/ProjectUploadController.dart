import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waslaa/core/class/statusrequest.dart';

class ProjectUploadController extends GetxController {
  // المتغيرات المطلوبة
  var specialization_id = "".obs;
  var token = ''.obs;
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final linkController = TextEditingController();
  final Rx<DateTime?> selectedDate = Rx<DateTime?>(null);
  final Rx<File?> mainImage = Rx<File?>(null); // الصورة الأساسية
  final RxList<File> additionalImages = <File>[].obs; // الصور الإضافية
  var skills = <Map<String, dynamic>>[].obs; // قائمة المهارات (id و name)
  var selectedSkillsIds = <int>[].obs;
  var statusRequest = StatusRequest.none.obs; // حالة الطلب

  // جلب المهارات من API
  Future<void> fetchPersonalData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token.value = prefs.getString('token') ?? '';
    String apiUrl =
        'https://wasla.icanforsoftware.com/api/edite/form/data/?api_password=AHMED\$2024';

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          "Authorization":
              "Bearer ${token.value}", // Include the token in the header
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['message'] == "المستخدم") {
          var personalData = responseData['data']['personalData'];
          specialization_id.value = personalData['specialization_id']
              .toString(); // Ensure the specialization ID is set
          // You can set other personal data fields as needed
        } else {
          Get.snackbar("خطأ", "فشل في جلب بيانات المستخدم.");
        }
      } else {
        Get.snackbar("خطأ",
            "فشل في الاتصال بالخادم. رمز الحالة: ${response.statusCode}");
      }
    } catch (error) {
      Get.snackbar("خطأ", "حدث خطأ أثناء الاتصال بالخادم: $error");
    }
  }

  Future<void> fetchSkills(String specializationId) async {
    String apiUrl =
        'https://wasla.icanforsoftware.com/api/skills/profiles/$specializationId?api_password=AHMED\$2024';

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['message'] == "تم الحصول على المهارات بنجاح") {
          // تحديث قائمة المهارات
          skills.assignAll(List<Map<String, dynamic>>.from(
              responseData['data']['skills'].map((skill) => {
                    'id': skill['id'],
                    'name': skill['name'],
                  })));
        } else {
          Get.snackbar("خطأ", "حدث خطأ أثناء جلب المهارات.");
        }
      } else {
        Get.snackbar("خطأ",
            "فشل في الاتصال بالخادم. رمز الحالة: ${response.statusCode}");
      }
    } catch (error) {
      Get.snackbar("خطأ", "حدث خطأ أثناء الاتصال بالخادم: $error");
    }
  }

  // اختيار الصورة الرئيسية
  Future<void> pickMainImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      mainImage.value = File(pickedFile.path);
    }
  }

  // اختيار الصور الإضافية
  Future<void> pickAdditionalImages() async {
    final pickedFiles = await ImagePicker().pickMultiImage();
    if (pickedFiles != null) {
      additionalImages.clear();
      additionalImages.addAll(
          pickedFiles.map((pickedFile) => File(pickedFile.path)).take(8));
    }
  }

  // اختيار التاريخ
  Future<void> pickDate() async {
    final pickedDate = await showDatePicker(
      context: Get.context!,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      selectedDate.value = pickedDate;
    }
  }

  void submitProject() async {
    if (titleController.text.isNotEmpty &&
        descriptionController.text.isNotEmpty &&
        mainImage.value != null &&
        additionalImages.length <= 8 &&
        selectedSkillsIds.isNotEmpty) {
      // Prepare the request
      String apiUrl =
          'https://wasla.icanforsoftware.com/api/add/user/project?api_password=AHMED\$2024';
      var request = http.MultipartRequest('POST', Uri.parse(apiUrl));
      request.headers['Authorization'] = 'Bearer ${token.value}';

      // Add the fields
      request.fields['title'] = titleController.text;
      request.fields['description'] = descriptionController.text;
      request.fields['date_comletion'] = selectedDate.value != null
          ? DateFormat('yyyy-MM-dd').format(selectedDate.value!)
          : '';
      request.fields['link'] = linkController.text;
      print(request.fields['date_comletion']);

      // Add the main image
      request.files.add(await http.MultipartFile.fromPath(
        'image',
        mainImage.value!.path,
      ));

      // Add additional images
      for (var file in additionalImages) {
        request.files.add(await http.MultipartFile.fromPath(
          'files[]',
          file.path,
        ));
      }

      // Add selected skills
      int index = 0;
      for (var skill in selectedSkillsIds) {
        request.fields['skills[$index]'] = skill.toString();
        index++;
      }

      statusRequest.value = StatusRequest.loading;

      // Send the request
      try {
        final response = await request.send();
        final responseData = await http.Response.fromStream(response);

        if (response.statusCode == 201) {
          statusRequest.value = StatusRequest.none;
          Get.offAllNamed("/HomeScreen");
          Get.snackbar("نجاح", "تم رفع المشروع بنجاح",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              titleText: Text(
                "نجاح",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 15.sp),
              ),
              messageText: Text(
                "تم رفع المشروع بنجاح",
                style: TextStyle(color: Colors.white, fontSize: 13.sp),
              ));
        } else {
          statusRequest.value = StatusRequest.none;
          final errorData = json.decode(responseData.body);
          String errorMessage = "فشل في رفع المشروع:";

          if (errorData['errors'] != null) {
            // Display errors for specific fields
            errorData['errors'].forEach((key, value) {
              String fieldMessage = value.join(', ');
              Get.snackbar("خطأ في $key", fieldMessage,
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  titleText: Text(
                    "خطأ",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 15.sp),
                  ),
                  messageText: Text(
                    fieldMessage,
                    style: TextStyle(color: Colors.white, fontSize: 13.sp),
                  ));
            });
          } else {
            Get.snackbar("خطأ", "فشل في رفع المشروع",
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red,
                titleText: Text(
                  "خطأ",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 15.sp),
                ));
          }
        }
      } catch (error) {
        statusRequest.value = StatusRequest.none;
        Get.snackbar("خطأ", "حدث خطأ أثناء رفع المشروع: $error",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            titleText: Text(
              "خطأ",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 15.sp),
            ),
            messageText: Text(
              "يرجى المحاولة مرة أخرى",
              style: TextStyle(color: Colors.white, fontSize: 13.sp),
            ));
      }
    } else {
      statusRequest.value = StatusRequest.none;
      Get.snackbar("خطأ", "تأكد من تعبئة كل الحقول واختيار الصور بشكل صحيح",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          titleText: Text(
            "خطأ",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 15.sp),
          ),
          messageText: Text(
            "تأكد من تعبئة كل الحقول واختيار الصور بشكل صحيح",
            style: TextStyle(color: Colors.white, fontSize: 13.sp),
          ));
    }
  }
  // تقديم المشروع

  @override
  void onInit() async {
    super.onInit();
    // Fetch personal data and skills in order
    await fetchPersonalData();
    await fetchSkills(specialization_id.value);
    print("Specialization ID: ${specialization_id.value}");
  }
}
