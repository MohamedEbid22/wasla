import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class AllDealDetailsController extends GetxController {
  var projectData = <String, dynamic>{}.obs;
  var projectDataDetails = <String, dynamic>{}.obs;

  var isLoading = false.obs;
  var description = "".obs;
  var max_cost = 0.obs;
  var min_cost = 0.obs;
  var deidline = "".obs;
  var status = 0.obs;
  var date = "".obs;
  var files = <dynamic>[].obs;
  var skills = <dynamic>[].obs;
  var deal_requests = <dynamic>[].obs;
  var userType = "".obs;
  var typeuser = 0.obs;
  var token = "".obs;

  var offerVisible = false.obs; // تعديل اسم المتغير ليكون أكثر وضوحًا
  var offers = <Map<String, String>>[].obs;

  @override
  void onInit() async {
    super.onInit();

    SharedPreferences prefs = await SharedPreferences.getInstance();
    userType.value = prefs.getString('usertype') ?? '';
    token.value = prefs.getString('token') ?? '';

    if (userType.value == 'FREALANCER_USER' ||
        userType.value == 'CRAFTSMAN_USER') {
      typeuser.value = 2;
    } else if (userType.value == 'CLIENT_USER') {
      typeuser.value = 1;
    } else {
      typeuser.value = 0;
    }
    print(typeuser);
    if (Get.arguments is Map<String, dynamic>) {
      projectData.assignAll(Get.arguments);
    }
    print(projectData['id']);
    if (projectData['id'] != null) {
      fetchProjectData(projectData['id']);
    }
  }

  /// جلب بيانات المشروع من API
  Future<void> fetchProjectData(int id) async {
    try {
      isLoading.value = true;
      final url = Uri.parse(
          "https://wasla.icanforsoftware.com/api/deal/info/$id?api_password=AHMED\$2024");

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['data'] != null) {
          var project = jsonResponse['data'];
          projectDataDetails.addAll(project);
          description.value = project['description'] ?? "";
          max_cost.value = project['max_cost'] ?? 0;
          min_cost.value = project['min_cost'] ?? 0;
          deidline.value = project['deidline']?.toString() ?? "";
          status.value = project['status'] ?? 0;
          date.value = project['date'] ?? "";
          files.value = project['files'] ?? [];
          skills.value = project['skills'] ?? [];

          print(project);

          // Convert deal_requests map to a list
          if (project['deal_requests'].length == 1) {
            deal_requests.value = List.from(project['deal_requests'] ?? []);
          } else {
            if (project['deal_requests'] is Map) {
              deal_requests.value = project['deal_requests'].values.toList();
            } else {
              deal_requests.value = [];
            }
          }

          print("العروض المتاحة: ${deal_requests.length}");
        }
      } else {
        Get.snackbar("خطأ", "فشل في جلب بيانات المشروع.");
      }
    } catch (e) {
      print("حدث خطأ أثناء جلب البيانات: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void sendOffer({
    required int projectId,
    required String message,
    required String duration,
    required String amount,
    required int id,
  }) async {
    // التحقق من أن جميع الحقول ممتلئة
    if (message.isEmpty || duration.isEmpty || amount.isEmpty) {
      showSnackbar("خطأ", "يجب ملء جميع الحقول", Colors.red);
      return;
    }

    // التحقق من أن الحقول تحتوي على أرقام صحيحة
    double? durationValue = double.tryParse(duration);
    double? amountValue = double.tryParse(amount);

    if (durationValue == null || amountValue == null) {
      showSnackbar("خطأ", "مدة التنفيذ والمبلغ المطلوب يجب أن يكونا أرقامًا",
          Colors.red);
      return;
    }
    if (message.length < 100) {
      showSnackbar(
          "خطأ", "يجب أن يحتوي الوصف على 100 حرف على الأقل.", Colors.red);
      return;
    }

    double finalAmount = amountValue * 0.9;

    // رابط الـ API
    const String apiUrl =
        "https://wasla.icanforsoftware.com/api/request-on-deal?api_password=AHMED\$2024";

    // تجهيز البيانات للإرسال
    Map<String, String> body = {
      "deal_id": projectId.toString(),
      "description": message,
      "cost": amount,
      "deidline": duration,
      "will_paid": finalAmount.toString(),
      "persentage": "10",
    };

    try {
      isLoading.value = true; // بدء التحميل

      var response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: body,
      );

      isLoading.value = false; // إيقاف التحميل بعد الاستجابة

      if (response.statusCode == 201 || response.statusCode == 500) {
        var responseData = jsonDecode(response.body);

        fetchProjectData(id);
        Get.back();
        showSnackbar("نجاح", "تم إضافة العرض بنجاح", Colors.green);
      } else if (response.statusCode == 400) {
        var responseData = jsonDecode(response.body);
        print(responseData["message"]);

        showSnackbar("خطأ", "لقد قمت بإضافة طلب لهذا العرض مسبقًا", Colors.red);
      } else {
        print(response.body);
        showSnackbar("خطأ", "لقد قمت بإضافة طلب لهذا العرض مسبقًا", Colors.red);
      }
    } catch (e) {
      isLoading.value = false;
      showSnackbar("خطأ", "حدث خطأ أثناء الاتصال بالسيرفر", Colors.red);
    }
  }

// دالة لإظهار الرسائل بطريقة موحدة
  void showSnackbar(String title, String message, Color color) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: color,
      titleText: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
          fontSize: 15.sp,
        ),
        textDirection: TextDirection.rtl,
      ),
      messageText: Text(
        message,
        style: TextStyle(color: Colors.white, fontSize: 13.sp),
        textDirection: TextDirection.rtl,
      ),
    );
  }
}
