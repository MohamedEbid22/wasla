import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waslaa/core/class/statusrequest.dart';
import 'dart:convert';
import 'package:waslaa/core/function/showSnackbar.dart';

class LoginController extends GetxController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  var isPasswordVisible = false.obs;
  var statusRequest = StatusRequest.none.obs;

  String? validateUsername(String? value) {
    if (value == null || value.isEmpty) return "الرجاء إدخال البريد الإلكتروني";
    if (!RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$")
        .hasMatch(value)) {
      return "الرجاء إدخال بريد إلكتروني صالح";
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return "الرجاء إدخال كلمة المرور";
    if (value.length < 8) return "يجب أن تكون كلمة المرور على الأقل 8 أحرف";
    return null;
  }

  bool validateForm() {
    return formKey.currentState?.validate() ?? false;
  }

  Future<void> login() async {
    if (!validateForm()) return;

    statusRequest.value = StatusRequest.loading;

    try {
      final prefs = await SharedPreferences.getInstance();
      final FCM = await SharedPreferences.getInstance();

      final response = await http.post(
        Uri.parse("https://wasla.icanforsoftware.com/api/login"),
        body: {
          'email': usernameController.text,
          'password': passwordController.text,
          'fcm_token': FCM.getString('fcm_token') ?? '',
          'api_password': 'AHMED\$2024',
        },
      );

      final responseData = json.decode(response.body);

      switch (response.statusCode) {
        case 200:
          if (responseData['data'] != null) {
            await prefs.setString('token', responseData['data']['token']);
            await prefs.setString('userName', responseData['data']['name']);
            await prefs.setString('userEmail', responseData['data']['email']);
            await prefs.setInt('userId', responseData['data']['id']);
            await prefs.setString('usertype', responseData['data']['type']);
            await prefs.setBool('isLoginCompleted', true);

            Get.offAllNamed("/HomeScreen");
            showSnackbar("نجاح", "تم تسجيل الدخول بنجاح", isSuccess: true);
          }
          break;

        case 401:
          statusRequest.value = StatusRequest.none;
          showSnackbar("خطأ", "البريد الإلكتروني أو كلمة المرور غير صحيحة");
          break;

        case 402:
          statusRequest.value = StatusRequest.none;
          showSnackbar("خطأ", "لقد تم حذف الحساب");
          break;

        case 403:
          statusRequest.value = StatusRequest.none;
          final userId = responseData['data']['id'];
          final userEmail = responseData['data']['email'];
          print(
              "Redirecting to verification page with ID: $userId and Email: $userEmail");
          Get.toNamed("/Verificationemail", arguments: {
            "user_id": userId,
            "user_email": userEmail,
          });
          break;

        case 400:
          statusRequest.value = StatusRequest.none;
          showSnackbar("خطأ", "فشل في تسجيل الدخول");
          break;

        default:
          statusRequest.value = StatusRequest.none;
          showSnackbar("خطأ", responseData['message'] ?? "حدث خطأ غير متوقع");
      }
    } catch (e, stackTrace) {
      statusRequest.value = StatusRequest.none;
      print("Login Error: $e\n$stackTrace");
      showSnackbar("خطأ", "حدث خطأ أثناء الاتصال بالخادم");
    }
  }
}
