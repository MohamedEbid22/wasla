import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:waslaa/controller/Home/MyDealsController.dart';

class EditDealPageController extends GetxController {
  var deal_requests = 0.obs;
  var projectTitle = ''.obs;
  var projectDescription = ''.obs;
  var specialization = ''.obs;
  var isLoading = false.obs;
  var userType = ''.obs;
  var selectedSkillsIds = <int>[].obs; // قائمة ids للمهارات المختارة فقط
  var skills = <Map<String, dynamic>>[].obs; // قائمة المهارات (id و name)
  var token = ''.obs;
  var deliveryTime = RxInt(0);
  var budgetMin = RxInt(50);
  var budgetMax = RxInt(75);
  var selectedFiles = <PlatformFile>[].obs;
  var specialties = <Map<String, dynamic>>[].obs; // List of specialties
  var selectedSpecialty = ''.obs; // Add this
  var selectedSpecialtyId = ''.obs;

  final formKey = GlobalKey<FormState>();

  @override
  void onInit() async {
    super.onInit();
    // استدعاء projectData من Get.arguments
    var projectData = Get.arguments;

    // تعيين القيم من projectData
    if (projectData != null) {
      projectTitle.value = projectData['title'] ?? '';
      projectDescription.value = projectData['description'] ?? '';
      specialization.value = projectData['specialization'] ?? '';
      budgetMax.value = projectData['max_cost'] ?? 0;
      budgetMin.value = projectData['min_cost'] ?? 0;
      deliveryTime.value = projectData['deidline'] ?? 0;
      deal_requests.value = projectData['deal_requests'].length;
      print(projectTitle.value);
      print("/////////////////////////////////////////");
      print(projectData['deal_requests'].length);
      print("/////////////////////////////////////////");

      print(projectDescription.value);
      print(specialization.value);
      print(budgetMax);
      print(budgetMin);
      print(deliveryTime);
      print(projectData['skills']);
      print(projectData['files']);
      // تعيين skills

      // تعيين skills
      selectedSkillsIds.value = projectData['skills']
          .where((skill) => skill['id'] is int) // تأكد من أن id هو int
          .map<int>((skill) => skill['id'] as int)
          .toList();

      print(selectedSkillsIds.value);
      // تعيين files
      if (projectData['files'] != null) {
        selectedFiles.assignAll(
            List<Map<String, dynamic>>.from(projectData['files'])
                .map((file) => PlatformFile(
                      name: file['url'].split('/').last,
                      path: file['url'], // URL الملف
                      size: 0, // حجم افتراضي
                      identifier: file['id'].toString(), // حفظ ID الملف هنا
                    )));
      }
    }

    if (specialization.value.isNotEmpty) {
      var defaultSpecialty = specialties.firstWhere(
        (specialty) => specialty['name'] == specialization.value,
        orElse: () => {'name': 'اختر تخصصاً'}, // Default value if not found
      );
      selectedSpecialty.value = defaultSpecialty['name'];
    } else {
      selectedSpecialty.value =
          'اختر تخصصاً'; // أو قيمة افتراضية إذا لم يكن هناك تخصص
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    token.value = prefs.getString('token') ?? '';

    userType.value = prefs.getString('usertype') ?? '';

    String category = "craftsman";
    if (userType.value == 'FREALANCER_USER') {
      category = "freelance";
    } else if (userType.value == 'CRAFTSMAN_USER') {
      category = "craftsman";
    } else {
      category = "client";
    }

    await fetchSpecializations(category); // انتظر تحميل التخصصات

    if (specialization.value.isNotEmpty) {
      var defaultSpecialty = specialties.firstWhere(
        (specialty) =>
            specialty['id'].toString() == specialization.value.toString(),
        orElse: () => {},
      );

      if (defaultSpecialty.isNotEmpty) {
        selectedSpecialty.value = defaultSpecialty['name'];
      }
    }
  }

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
          // تحقق من أن التخصص الذي تم تمريره من المشروع موجود بالفعل
          var defaultSpecialty = specialties.firstWhere(
            (specialty) => specialty['name'] == specialization.value,
            orElse: () => {},
          );

          if (defaultSpecialty.isNotEmpty) {
            selectedSpecialty.value = defaultSpecialty['name'];
          }
          await fetchSkills(defaultSpecialty['id'].toString()); // تحديث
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
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          'specialization_id', defaultSpecialty['id'].toString());
      await fetchSkills(defaultSpecialty['id'].toString());
    }
  }

  void printSelectedSpecialtyId() {
    // التأكد من أن القيمة في specialization.value لا تحتوي على مسافات غير مرغوب فيها
    var selectedSpecialization = specialization.value.trim();

    // البحث عن التخصص المختار في قائمة التخصصات
    var defaultSpecialty = specialties.firstWhere(
      (specialty) => specialty['name']?.trim() == selectedSpecialization,
      orElse: () => {}, // إرجاع خريطة فارغة في حالة عدم العثور
    );

    if (defaultSpecialty.isNotEmpty) {
      print("${defaultSpecialty['id']}");
    } else {
      print("لم يتم العثور على التخصص المختار.");
    }
  }

  Future<void> deleteFileFromAPI(PlatformFile file) async {
    try {
      if (file.identifier == null || file.identifier!.isEmpty) {
        Get.snackbar("خطأ", "لم يتم العثور على معرف الملف.");
        return;
      }

      String fileId = file.identifier!; // استخدام id المخزن مباشرة
      print(fileId);
      String url =
          "https://wasla.icanforsoftware.com/api/delete-deal-file/$fileId?api_password=AHMED\$2024";

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Authorization": "Bearer ${token.value}", // تمرير التوكن في الهيدر
        },
      );

      if (response.statusCode == 201) {
        MyDealsController controller = Get.put(MyDealsController());
        selectedFiles.remove(file); // إزالة الملف من القائمة بعد نجاح الحذف
        controller.fetchDeals();
        Get.snackbar("نجاح", "تم حذف الملف بنجاح.");
      } else {
        Get.snackbar("خطأ", "فشل في حذف الملف، حاول مرة أخرى.");
      }
    } catch (e) {
      Get.snackbar("خطأ", "حدث خطأ أثناء حذف الملف.");
      print("Error deleting file: $e");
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
          print("ggggggg ${skills}");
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

  // دالة لإرسال النموذج
  Future<void> submitForm() async {
    if (!formKey.currentState!.validate()) {
      Get.snackbar("خطأ", "يرجى ملء جميع الحقول المطلوبة بشكل صحيح");
      return;
    }

    isLoading.value = true;

    // الحصول على التخصص ID
    String selectedSpecialtyId = specialties
        .firstWhere(
          (specialty) => specialty['name'] == selectedSpecialty.value,
          orElse: () => {'id': ''},
        )['id']
        .toString();

    if (selectedSpecialtyId.isEmpty) {
      Get.snackbar("خطأ", "يرجى اختيار التخصص.");
      isLoading.value = false;
      return;
    }

    // إنشاء البيانات لإرسالها كـ FormData
    var request = http.MultipartRequest(
      'POST',
      Uri.parse(
          "https://wasla.icanforsoftware.com/api/edite-deal?api_password=AHMED\$2024"),
    );

    request.headers['Authorization'] = "Bearer ${token.value}";

    // إضافة البيانات الأساسية
    request.fields['id'] = Get.arguments['id'].toString();
    request.fields['specialization_id'] = selectedSpecialtyId;
    request.fields['title'] = projectTitle.value;
    request.fields['description'] = projectDescription.value;
    request.fields['min_cost'] = budgetMin.value.toString();
    request.fields['max_cost'] = budgetMax.value.toString();
    request.fields['deidline'] = deliveryTime.value.toString();

    print(deliveryTime.value.toString());

    // إضافة المهارات

    for (int i = 0; i < selectedSkillsIds.length; i++) {
      request.fields['skills[$i]'] = selectedSkillsIds[i].toString();
    }

    // إضافة الملفات

    for (var file in selectedFiles) {
      // استبعاد الملفات التي مصدرها API وعدم رفعها مرة أخرى
      if (!file.path!.startsWith("/Uploads/Api/dealFiles/")) {
        request.files.add(await http.MultipartFile.fromPath(
          'files[]',
          file.path ?? "",
        ));
      }
    }

    try {
      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var decodedResponse = json.decode(responseData);

      if (response.statusCode == 201) {
        MyDealsController controller = Get.put(MyDealsController());
        controller.fetchDeals();
        Get.back();
        Get.back();
      } else {
        print(decodedResponse['message']);
        Get.snackbar("خطأ", decodedResponse['message'] ?? "فشل التعديل");
      }
    } catch (e) {
      Get.snackbar("خطأ", "حدث خطأ أثناء الاتصال بالخادم.");
      print("Error: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
