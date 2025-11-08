import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:waslaa/core/class/statusrequest.dart';

class VerifiEmailPassController extends GetxController {
  var verificationCode = List<String>.filled(7, '', growable: false).obs;
  final List<FocusNode> focusNodes = List.generate(7, (index) => FocusNode());
  int status = 0;
  int remainingTime = 300;
  bool canRequestNewCode = false;
  Timer? timer;
  late String user_email;
  late String user_id;
  var statusRequest = StatusRequest.none.obs; // حالة الطلب

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments.containsKey("user_email")) {
      user_email = Get.arguments["user_email"];
    } else {
      user_email = "";
      Get.snackbar(
        "خطأ",
        "لم يتم تمرير البريد الإلكتروني بشكل صحيح.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
      );
    }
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
    startTimer();
  }

  void startTimer() {
    timer = Timer.periodic(Duration(seconds: 1), (Timer timer) {
      if (remainingTime > 0) {
        remainingTime--;
        update();
      } else {
        canRequestNewCode = true;
        timer.cancel();
        update();
      }
    });
  }

  void onCodeChanged(String value, int index) {
    if (value.isNotEmpty &&
        value.length == 1 &&
        RegExp(r'^[a-zA-Z0-9]$').hasMatch(value)) {
      verificationCode[index] = value;
      if (index < 6) {
        FocusScope.of(Get.context!).requestFocus(focusNodes[index + 1]);
      }
    } else {
      verificationCode[index] = '';
      if (index > 0) {
        FocusScope.of(Get.context!).requestFocus(focusNodes[index - 1]);
      }
    }
    update();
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
  // Network connectivity check

  Future<void> verifyCode() async {
    String enteredCode = verificationCode.join('');
    if (enteredCode.length != 7) {
      showSnackBar(
        "خطأ",
        "رمز التحقق يجب أن يتكون من 7 أحرف/أرقام.",
        false, // This is a failure case, so 'false' will display the error style
      );
      return;
    }

    final url =
        'https://wasla.icanforsoftware.com/api/check/forget/password/code';

    try {
      final response = await http.post(
        Uri.parse(url),
        body: {
          'api_password': 'AHMED\$2024',
          'code': enteredCode,
          'user_id': user_id,
        },
      );
      statusRequest.value = StatusRequest.loading;

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        final message = responseBody['message'];

        if (message == 'قم بادخال كلمة المرور الجديدة') {
          status = 1;
          showSnackBar(
            "نجاح",
            "تم التحقق بنجاح",
            true, // Success case, so 'true' will display the success style
          );
          statusRequest.value = StatusRequest.none;
        } else if (message == 'الكود الذي أدخلته غير صحيح') {
          status = 0;
          showSnackBar(
            "خطأ",
            "رمز التحقق غير صحيح، يرجى المحاولة مرة أخرى",
            false,
          );
          statusRequest.value = StatusRequest.none;
        } else {
          showSnackBar(
            "خطأ",
            "رمز التحقق غير صحيح، يرجى المحاولة مرة أخرى",
            false,
          );
        }
        statusRequest.value = StatusRequest.none;
      } else {
        showSnackBar(
          "خطأ",
          "رمز التحقق غير صحيح، يرجى المحاولة مرة أخرى",
          false,
        );
        statusRequest.value = StatusRequest.none;
      }
    } catch (e) {
      showSnackBar(
        "خطأ",
        "حدث خطأ في الاتصال، يرجى المحاولة لاحقًا.",
        false,
      );
      print("Error: $e");
      statusRequest.value = StatusRequest.none; // Print the error for debugging
    }
  }

  void requestNewCode() {
    if (canRequestNewCode) {
      remainingTime = 300;
      canRequestNewCode = false;
      verificationCode.fillRange(0, 7, '');
      startTimer();
      showSnackBar(
        "طلب جديد",
        "تم إرسال رمز تحقق جديد إلى بريدك الإلكتروني.",
        true,
      );
      update();
    }
  }

  @override
  void onClose() {
    timer?.cancel();
    super.onClose();
  }
}
