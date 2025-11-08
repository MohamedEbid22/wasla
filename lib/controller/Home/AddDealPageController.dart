import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class AddDealPageController extends GetxController {
  // Reactive fields
  var projectTitle = ''.obs;
  var specialization = ''.obs;
  var projectDescription = ''.obs;
  var budget = ''.obs;
  var deliveryTime = ''.obs;
  var requiredSkills = ''.obs;
  var token = ''.obs;
  var userName = ''.obs;
  var userType = ''.obs; // استخدم string بدلاً من int
  var typeuser = 0.obs;
  var skills = <Map<String, dynamic>>[].obs; // قائمة المهارات (id و name)
  var selectedSkillsIds = <int>[].obs; // قائمة ids للمهارات المختارة فقط
  var specialties = <Map<String, dynamic>>[].obs; // List of specialties
  var selectedSpecialty = ''.obs; // Add this
  var isLoading = false.obs; // Add loading state

  final formKey = GlobalKey<FormState>();

  RxInt? budgetMin = RxInt(50);
  RxInt? budgetMax = RxInt(75);

  var selectedFiles = <PlatformFile>[].obs;

  Future<void> fetchSpecializations(String category) async {
    String apiUrl = 'https://wasla.icanforsoftware.com/api/get/specialization';

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        body: {
          'category': category,
          'api_password': 'AHMED\$2024',
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['message'] == 200) {
          specialties.value = responseData['data']
              .map<Map<String, dynamic>>((specialty) => {
                    'id': specialty['id'],
                    'name': specialty['name'],
                  })
              .toList();

          // تعيين التخصص الافتراضي إذا كان موجوداً
          var defaultSpecialty = specialties.firstWhere(
            (specialty) => specialty['name'] == specialization.value,
            orElse: () => {}, // Return an empty map instead of null
          );

          if (defaultSpecialty.isNotEmpty) {
            selectedSpecialty.value = defaultSpecialty['name'];
          }
        } else {
          Get.snackbar(
            "خطأ",
            responseData['data'] ?? "حدث خطأ أثناء جلب التخصصات.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            titleText: Text(
              "خطأ",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 15.sp,
              ),
              textDirection: TextDirection.rtl,
            ),
            messageText: Text(
              responseData['data'] ?? "حدث خطأ، يرجى المحاولة لاحقًا.",
              style: TextStyle(color: Colors.white, fontSize: 13.sp),
              textDirection: TextDirection.rtl,
            ),
          );
        }
      } else {
        Get.snackbar(
          "خطأ",
          "فشل في الاتصال بالخادم. رمز الحالة: ${response.statusCode}",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          titleText: Text(
            "خطأ",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 15.sp,
            ),
            textDirection: TextDirection.rtl,
          ),
          messageText: Text(
            "حدث خطأ. يرجى المحاولة لاحقًا.",
            style: TextStyle(color: Colors.white, fontSize: 13.sp),
            textDirection: TextDirection.rtl,
          ),
        );
      }
    } catch (error) {
      Get.snackbar(
        "خطأ",
        "حدث خطأ أثناء الاتصال بالخادم: $error",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        titleText: Text(
          "خطأ",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 15.sp,
          ),
          textDirection: TextDirection.rtl,
        ),
        messageText: Text(
          "حدث خطأ أثناء الاتصال بالخادم.",
          style: TextStyle(color: Colors.white, fontSize: 13.sp),
          textDirection: TextDirection.rtl,
        ),
      );
    }
    var defaultSpecialty = specialties.firstWhere(
      (specialty) => specialty['name'] == specialization.value,
      orElse: () => {},
    );

    if (defaultSpecialty.isNotEmpty) {
      selectedSpecialty.value = defaultSpecialty['name'];
      // استدعاء fetchJobTitles بعد تعيين التخصص

      await fetchSkills(defaultSpecialty['id'].toString());
    }
  }

  Future<void> pickFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: true,
      );

      if (result != null) {
        selectedFiles.addAll(result.files.take(4 - selectedFiles.length));
      }
    } catch (e) {
      print("Error picking files: $e");
    }
  }

  void removeFile(PlatformFile file) {
    selectedFiles.remove(file);
  }

  Future<void> getUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token.value = prefs.getString('token') ?? '';
    userName.value = prefs.getString('userName') ?? '';
    userType.value = prefs.getString('usertype') ?? '';

    // تحديد قيمة typeuser بناءً على userType
    if (userType.value == 'FREALANCER_USER' ||
        userType.value == 'CRAFTSMAN_USER') {
      typeuser.value = 2;
    } else if (userType.value == 'CLIENT_USER') {
      typeuser.value = 1;
    } else {
      typeuser.value = 0;
    }
  }

  // Form Key for validation

  // Validation methods
  String? validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال عنوان المشروع';
    }
    return null;
  }

  String? validateSpecialization(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى اختيار التخصص';
    }
    return null;
  }

  String? validateDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال وصف المشروع';
    }
    return null;
  }

  String? validateBudget(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى اختيار الميزانية المتوقعة';
    }
    return null;
  }

  String? validateDeliveryTime(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال المدة المتوقعة للتسليم';
    }
    if (int.tryParse(value) == null) {
      return 'يرجى إدخال عدد أيام صحيح';
    }
    return null;
  }

  String? validateSkills(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال المهارات المطلوبة';
    }
    return null;
  }

  // Submit method

  void submitForm(context) async {
    if (formKey.currentState!.validate()) {
      isLoading.value = true; // بدء التحميل

      var specializationId = specialties.firstWhere(
        (specialty) => specialty['name'] == selectedSpecialty.value,
        orElse: () => {'id': ''},
      )['id'];

      if (specializationId == '') {
        Get.snackbar(
          "خطأ",
          "يرجى اختيار التخصص.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          titleText: Text(
            "خطأ",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 15.sp,
            ),
            textDirection: TextDirection.rtl,
          ),
          messageText: Text(
            "يرجى اختيار التخصص.",
            style: TextStyle(color: Colors.white, fontSize: 13.sp),
            textDirection: TextDirection.rtl,
          ),
        );
        isLoading.value = false;
        return;
      }

      String apiUrl =
          'https://wasla.icanforsoftware.com/api/post-deal?api_password=AHMED\$2024';
      var request = http.MultipartRequest('POST', Uri.parse(apiUrl));

      request.headers['Authorization'] = 'Bearer ${token.value}';

      request.fields.addAll({
        'specialization_id': specializationId.toString(),
        'title': projectTitle.value,
        'description': projectDescription.value,
        'min_cost': budgetMin?.value.toString() ?? '50',
        'max_cost': budgetMax?.value.toString() ?? '500',
        'deidline': deliveryTime.value,
      });

      int index = 0;
      for (var skillId in selectedSkillsIds) {
        request.fields['skills[$index]'] = skillId.toString();
        index++;
      }

      for (var file in selectedFiles) {
        request.files.add(await http.MultipartFile.fromPath(
          'files[]',
          file.path!,
        ));
      }

      try {
        var response = await request.send();
        var responseBody = await response.stream.bytesToString();
        var jsonResponse = json.decode(responseBody);

        if (response.statusCode == 201) {
          Get.snackbar(
            "نجاح",
            jsonResponse['message'] ?? 'المشروع قيد المراجعة',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            titleText: Text(
              "نجاح",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 15.sp,
              ),
              textDirection: TextDirection.rtl,
            ),
            messageText: Text(
              jsonResponse['message'] ?? 'المشروع قيد المراجعة',
              style: TextStyle(color: Colors.white, fontSize: 13.sp),
              textDirection: TextDirection.rtl,
            ),
          );
          Get.offAllNamed("/HomeScreen");
        } else {
          String errorMsg = jsonResponse['message'] ?? 'حدث خطأ غير متوقع';
          if (jsonResponse.containsKey('errors')) {
            errorMsg += "\n" + jsonResponse['errors'].values.join("\n");
          }
          Get.snackbar(
            "خطأ",
            errorMsg,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            titleText: Text(
              "خطأ",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 15.sp,
              ),
              textDirection: TextDirection.rtl,
            ),
            messageText: Text(
              errorMsg,
              style: TextStyle(color: Colors.white, fontSize: 13.sp),
              textDirection: TextDirection.rtl,
            ),
          );
        }
      } catch (e) {
        Get.snackbar(
          "خطأ",
          "حدث خطأ أثناء إرسال المشروع: $e",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          titleText: Text(
            "خطأ",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 15.sp,
            ),
            textDirection: TextDirection.rtl,
          ),
          messageText: Text(
            "حدث خطأ أثناء إرسال المشروع: $e",
            style: TextStyle(color: Colors.white, fontSize: 13.sp),
            textDirection: TextDirection.rtl,
          ),
        );
      } finally {
        isLoading.value = false; // إنهاء التحميل بعد استلام الرد
      }
    } else {
      Get.snackbar(
        "خطأ",
        'يرجى ملء جميع الحقول المطلوبة بشكل صحيح',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        titleText: Text(
          "خطأ",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 15.sp,
          ),
          textDirection: TextDirection.rtl,
        ),
        messageText: Text(
          'يرجى ملء جميع الحقول المطلوبة بشكل صحيح',
          style: TextStyle(color: Colors.white, fontSize: 13.sp),
          textDirection: TextDirection.rtl,
        ),
      );
      isLoading.value = false;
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

  @override
  void onInit() async {
    super.onInit();
    print("category");
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token.value = prefs.getString('token') ?? '';
    userName.value = prefs.getString('userName') ?? '';
    userType.value = prefs.getString('usertype') ?? '';
    String category = "craftsman";
    if (userType.value == 'FREALANCER_USER') {
      category = "freelance";
    } else if (userType.value == 'CRAFTSMAN_USER') {
      category = "craftsman";
    } else {
      category = "client";
    }
    print(category);

    fetchSpecializations(category);
    getUserData();
  }
}
