import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:waslaa/core/class/statusrequest.dart';

class Forgetpasscontroller extends GetxController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController emailController =
      TextEditingController(); // Controller for email input
  var statusRequest = StatusRequest.none.obs; // حالة الطلب

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال عنوان البريد الإلكتروني'; // Please enter your email address
    }
    // Simple regex for email validation
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
      return 'يرجى إدخال بريد إلكتروني صالح'; // Please enter a valid email
    }
    return null; // Return null if the input is valid
  }

  // دالة لمساعدتك في عرض الرسائل عبر Get.snackbar
  void showSnackBar(String title, String message, bool isSuccess) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isSuccess ? Colors.green : Colors.red,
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

  Future<void> send() async {
    if (formKey.currentState!.validate()) {
      String email = emailController.text;
      statusRequest.value = StatusRequest.loading;

      try {
        String apiUrl =
            "https://wasla.icanforsoftware.com/api/send/forget/password/code";
        Map<String, String> queryParameters = {
          "api_password": "AHMED\$2024",
          "email": email,
        };

        final response = await http.post(
          Uri.parse(apiUrl).replace(queryParameters: queryParameters),
        );

        final responseBody = json.decode(response.body);

        print(
            "Response status: ${response.statusCode}"); // طباعة حالة الاستجابة
        print("Response body: $responseBody"); // طباعة نص الاستجابة

        if (response.statusCode == 200 || response.statusCode == 400) {
          if (responseBody["data"] != null && responseBody["data"] is int) {
            // تأكد من أن "data" هو عدد صحيح
            int data = responseBody["data"];
            print(data);
            if (data > 0) {
              showSnackBar("نجاح", responseBody["message"], true);
              Get.toNamed("/VerifiEmailPass", arguments: {
                "user_email": email,
                "user_id": responseBody["data"], // Passing the data value
              });
            } else {
              showSnackBar("خطأ",
                  " عنوان البريد الإلكتروني غير صحيح او غير مسجل", false);
            }
            statusRequest.value = StatusRequest.none;
          } else {
            statusRequest.value = StatusRequest.none;
            // في حالة عدم وجود data أو كان نوعه غير صحيح
            showSnackBar(
                "خطأ", " عنوان البريد الإلكتروني غير صحيح او غير مسجل", false);
          }
        } else {
          statusRequest.value = StatusRequest.none;
          showSnackBar(
              "خطأ", " عنوان البريد الإلكتروني غير صحيح او غير مسجل", false);
        }
      } catch (e) {
        statusRequest.value = StatusRequest.none;
        print("Error: $e"); // طباعة تفاصيل الخطأ
        showSnackBar(
            "خطأ", "تعذر الاتصال بالخادم. تحقق من اتصالك بالإنترنت.", false);
      }
    }
  }
}
