import 'dart:convert';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:waslaa/core/class/statusrequest.dart';

class SignupController extends GetxController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  int userType = 0; // 1 for مقدّم خدمة, 2 for طالب خدمة
  int serviceType = 0; // 1 for مستقل, 2 for حرفي
  var selectedSpecialty = ''.obs; // Use observable for reactive updates
  var specialties = <Map<String, dynamic>>[].obs; // List of specialties
  var isPasswordVisible = false.obs;
  var searchText = ''.obs; // إضافة متغير البحث
  var searchTerm = ''.obs;
  var searchTermJobTitle = ''.obs;
  var jobTitles = <Map<String, String>>[].obs;
  var selectedJobTitle = ''.obs;
  TextEditingController searchControllerJobTitle = TextEditingController();
  TextEditingController searchController = TextEditingController();

  StatusRequest? statusRequest = StatusRequest.none;

  // دالة لجلب التخصصات من API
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

      // تحقق من حالة الاستجابة
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['message'] == 200) {
          specialties.value = responseData['data']
              .map<Map<String, dynamic>>((specialty) => {
                    'id': specialty['id'],
                    'name': specialty['name'],
                  })
              .toList();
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
        // التعامل مع حالة الاستجابة غير الناجحة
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
  }

  Future<void> fetchJobTitles(String specializationId) async {
    String apiUrl =
        'https://wasla.icanforsoftware.com/api/job/titles/$specializationId?api_password=AHMED\$2024';

    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        if (responseData['message'] == 200) {
          jobTitles.value =
              responseData['data'].map<Map<String, String>>((job) {
            return {
              'id': job['id'].toString(),
              'name':
                  job['name']?.toString() ?? '', // تأكد من تحويل القيمة إلى نص
            };
          }).toList();
          print("Job titles fetched successfully");
        } else {
          Get.snackbar(
            "خطأ",
            responseData['data'] ?? "حدث خطأ أثناء جلب المسميات الوظيفية.",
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
      print("Error: $error"); // طباعة الخطأ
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
  }

  // دالة لاختيار نوع المستخدم
  void selectUserType(int value) {
    userType = value;
    update();

    if (userType == 2) {
      // طالب خدمة
      serviceType = 0; // اختار نوع الخدمة افتراضيًا
      fetchSpecializations('client'); // جلب التخصصات للمستقلين

// جلب التخصصات للمستقلين
      // جلب التخصصات للمستقلين
    }

    selectedSpecialty.value =
        'اختر تخصصك'; // اجعل القيمة الافتراضية هي "اختر تخصصك"
    update();
  }

  // دالة لاختيار التخصص وطباعة الـ id

  // دالة للتبديل بين إظهار وإخفاء كلمة المرور
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
    update();
  }

  // دالة للتحقق من صحة البيانات
  void validateForm() {
    formKey.currentState?.save();
  }

  // دالة للتحقق من صحة اسم المستخدم
  String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return "الرجاء إدخال اسم المستخدم";
    }
    return null;
  }

  // دالة للتحقق من صحة البريد الإلكتروني
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return "الرجاء إدخال البريد الإلكتروني";
    }
    if (!RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$")
        .hasMatch(value)) {
      return "الرجاء إدخال بريد إلكتروني صالح";
    }
    return null;
  }

  // دالة للتحقق من صحة كلمة المرور
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return "الرجاء إدخال كلمة المرور";
    } else if (value.length < 8) {
      return "يجب أن تكون كلمة المرور على الأقل 8 أحرف";
    }
    return null;
  }

  // دالة للتحقق من تطابق كلمة المرور
  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return "الرجاء إدخال تأكيد كلمة المرور";
    } else if (value != passwordController.text) {
      return "كلمة المرور غير متطابقة";
    }
    return null;
  }

  // دالة لاختيار نوع الخدمة
  void selectServiceType(int value) {
    serviceType = value;
    update();

    if (serviceType == 1) {
      // مستقل
      fetchSpecializations('freelance'); // جلب التخصصات للمستقلين
    } else if (serviceType == 2) {
      // حرفي
      fetchSpecializations('craftsman'); // جلب التخصصات للمستقلين
    }

    selectedSpecialty.value =
        'اختر تخصصك'; // اجعل القيمة الافتراضية هي "اختر تخصصك"
    update();
  }

// دالة لاختيار المسمى الوظيفي
  void selectJobTitle(String jobTitleName) {
    var jobTitle = jobTitles.firstWhere(
      (element) => element['name'] == jobTitleName,
      orElse: () => {}, // خريطة فارغة إذا لم يتم العثور على المسمى
    );

    if (jobTitle.isNotEmpty) {
      selectedJobTitle.value = jobTitle['id']!;
      print('Selected Job Title ID: ${selectedJobTitle.value}');
    } else {
      print('Job title not found!');
    }
    update();
  }

  // دالة للتسجيل
  // دالة للتسجيل
  Future<void> signup() async {
    validateForm();

    if (userType == 0) {
      Get.snackbar(
        "تنبيه",
        "الرجاء اختيار نوع المستخدم (مقدم خدمة أو طالب خدمة)",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        titleText: Text(
          "تنبيه",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 15.sp,
          ),
          textDirection: TextDirection.rtl,
        ),
        messageText: Text(
          "الرجاء اختيار نوع المستخدم (مقدم خدمة أو طالب خدمة)",
          style: TextStyle(color: Colors.white, fontSize: 13.sp),
          textDirection: TextDirection.rtl,
        ),
      );
      return;
    }

    if (userType == 1 && serviceType == 0) {
      Get.snackbar(
        "تنبيه",
        "الرجاء اختيار نوع الخدمة (مستقل أو حرفي)",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        titleText: Text(
          "تنبيه",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 15.sp,
          ),
          textDirection: TextDirection.rtl,
        ),
        messageText: Text(
          "الرجاء اختيار نوع الخدمة (مستقل أو حرفي)",
          style: TextStyle(color: Colors.white, fontSize: 13.sp),
          textDirection: TextDirection.rtl,
        ),
      );
      return;
    }

    if (selectedSpecialty.value == '' ||
        selectedSpecialty.value == 'اختر تخصصك') {
      Get.snackbar(
        "تنبيه",
        "الرجاء اختيار تخصص",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        titleText: Text(
          "تنبيه",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 15.sp,
          ),
          textDirection: TextDirection.rtl,
        ),
        messageText: Text(
          "الرجاء اختيار تخصص",
          style: TextStyle(color: Colors.white, fontSize: 13.sp),
          textDirection: TextDirection.rtl,
        ),
      );
      return;
    }

    // البحث عن الـ id الخاص بالتخصص المختار
    var specialty = specialties.firstWhere(
      (element) => element['name'] == selectedSpecialty.value,
      orElse: () => {},
    );

    if (specialty.isEmpty) {
      Get.snackbar(
        "خطأ",
        "لم يتم العثور على التخصص المختار.",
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
          "الرجاء اختيار تخصص صحيح.",
          style: TextStyle(color: Colors.white, fontSize: 13.sp),
          textDirection: TextDirection.rtl,
        ),
      );
      return;
    }

    int specializationId = specialty['id'];

    if (formKey.currentState?.validate() ?? false) {
      statusRequest = StatusRequest.loading;
      update();

      try {
        final response = await http.post(
          Uri.parse("https://wasla.icanforsoftware.com/api/signUp"),
          body: {
            "email": emailController.text,
            "password": passwordController.text,
            "password_confirmation": confirmPasswordController.text,
            "name": usernameController.text,
            "type": userType == 2
                ? "cliant"
                : serviceType == 1
                    ? "freelance"
                    : "craftsman",
            "api_password": "AHMED\$2024",
            "specialization": specializationId.toString(),
            "jobTitle":
                selectedJobTitle.value.isEmpty ? "1" : selectedJobTitle.value,
          },
        );

        final responseData = json.decode(response.body);

        if (response.statusCode == 200 ||
            (response.statusCode == 201 &&
                responseData["message"] == "تفقد البريد الالكتروني")) {
          int userId = responseData["data"]["user"]["id"];
          String useremail = responseData["data"]["user"]["email"];

          Get.snackbar(
            "نجاح",
            "تم تسجيل حسابك بنجاح.",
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
              "تم تسجيل حسابك بنجاح.",
              style: TextStyle(color: Colors.white, fontSize: 13.sp),
              textDirection: TextDirection.rtl,
            ),
          );

          statusRequest = StatusRequest.none;
          Get.toNamed("/Verificationemail",
              arguments: {"user_id": userId, "user_email": useremail});
        } else if (response.statusCode == 422) {
          statusRequest = StatusRequest.none;

          final errors = responseData["errors"] ?? {};
          if (errors.containsKey("email")) {
            Get.snackbar(
              "خطأ",
              errors["email"]?.first ?? "حدث خطأ، يرجى المحاولة لاحقًا.",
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
                errors["email"]?.first ?? "حدث خطأ، يرجى المحاولة لاحقًا.",
                style: TextStyle(color: Colors.white, fontSize: 13.sp),
                textDirection: TextDirection.rtl,
              ),
            );
          } else {
            Get.snackbar(
              "خطأ",
              responseData["message"] ?? "حدث خطأ، يرجى المحاولة لاحقًا.",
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
                responseData["message"] ?? "حدث خطأ، يرجى المحاولة لاحقًا.",
                style: TextStyle(color: Colors.white, fontSize: 13.sp),
                textDirection: TextDirection.rtl,
              ),
            );
          }
        } else {
          statusRequest = StatusRequest.none;
          Get.snackbar(
            "خطأ",
            responseData["message"] ?? "حدث خطأ، يرجى المحاولة لاحقًا.",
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
              responseData["message"] ?? "حدث خطأ، يرجى المحاولة لاحقًا.",
              style: TextStyle(color: Colors.white, fontSize: 13.sp),
              textDirection: TextDirection.rtl,
            ),
          );
        }
        update();
      } catch (e) {
        statusRequest = StatusRequest.none;
        update();

        Get.snackbar(
          "خطأ",
          "حدث خطأ أثناء الاتصال بالخادم.",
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
    } else {
      print("الرجاء ملء الحقول بشكل صحيح");
    }
  }

  @override
  void onClose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
