import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Changepasscontroller extends GetxController {
  // TextEditingControllers for the password fields
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // Form key
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  late String user_id;

  // Variables to store saved values
  String? savedPassword;

  @override
  void onInit() {
    super.onInit();

    if (Get.arguments != null && Get.arguments.containsKey("user_id")) {
      user_id = Get.arguments["user_id"].toString();
    } else {
      user_id = "";
      Get.snackbar(
        "خطأ",
        "لم يتم تمرير البريد الإلكتروني بشكل صحيح.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
      );
    }
  }

  // Validation method for the original password
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return "الرجاء إدخال كلمة المرور";
    } else if (value.length < 6) {
      return "يجب أن تكون كلمة المرور على الأقل 6 أحرف";
    }
    return null;
  }

  // Validation method for the confirmation password
  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return "الرجاء إدخال تأكيد كلمة المرور";
    } else if (value != passwordController.text) {
      return "كلمة المرور غير متطابقة";
    }
    return null;
  }

  // Method to handle form submission and API request
  Future<void> submitForm() async {
    formKey.currentState!.save();
    print("Entered Password: ${passwordController.text}");
    print("Entered Confirm Password: ${confirmPasswordController.text}");

    if (formKey.currentState!.validate()) {
      formKey.currentState!.save(); // Save the values via onSaved
      // API Request
      final url =
          'https://wasla.icanforsoftware.com/api/change/password?api_password=AHMED\$2024&new_password=${passwordController.text}&new_password_confirmation=${confirmPasswordController.text}&user_id=$user_id';

      try {
        final response = await http.post(Uri.parse(url));

        if (response.statusCode == 200) {
          final responseBody = json.decode(response.body);
          final message = responseBody['message'];

          if (message == 'تم تحديث كلمة المرور بنجاح') {
            Get.snackbar(
              "نجاح",
              "تم تحديث كلمة المرور بنجاح",
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
            // Navigate to LoginScreen after successful password change
            Get.offAllNamed("/LoginScreen");
          } else if (message == 'المستخدم خطاء id') {
            Get.snackbar(
              "خطأ",
              "حدث خطأ في معرف المستخدم، يرجى المحاولة لاحقًا.",
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
          } else {
            Get.snackbar(
              "خطأ",
              "حدث خطأ غير متوقع، يرجى المحاولة لاحقًا.",
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
          }
        } else {
          Get.snackbar(
            "خطأ",
            "حدث خطأ في الاتصال بالإنترنت، يرجى المحاولة لاحقًا.",
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } catch (e) {
        Get.snackbar(
          "خطأ",
          "حدث خطأ في الاتصال، يرجى المحاولة لاحقًا.",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        print("Error: $e"); // Print the error for debugging
      }
    }
  }

  // Dispose controllers
  @override
  void onClose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
