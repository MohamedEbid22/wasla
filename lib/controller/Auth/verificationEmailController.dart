import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:waslaa/core/class/statusrequest.dart';

class VerificationEmailController extends GetxController {
  var verificationCode =
      List<String>.filled(7, '', growable: false).obs; // تغيير الحجم إلى 7
  final List<FocusNode> focusNodes =
      List.generate(7, (index) => FocusNode()); // تغيير الحجم إلى 7
  int status = 0;
  var statusRequest = StatusRequest.none.obs; // حالة الطلب
  int remainingTime = 300;
  bool canRequestNewCode = false;
  Timer? timer;
  final arguments = Get.arguments;
  late String user_email;
  late int userId; // تعريف متغير لتخزين البريد الإلكتروني

  void onInit() {
    super.onInit();
    // التأكد من وجود البيانات في arguments
    if (Get.arguments != null && Get.arguments.containsKey("user_email")) {
      user_email = Get.arguments["user_email"];
    }
    if (Get.arguments != null && Get.arguments.containsKey("user_id")) {
      userId = Get.arguments["user_id"];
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
    if (value.length == 1 && RegExp(r'^\d$').hasMatch(value)) {
      verificationCode[index] = value;
      if (index < 6) {
        // تعديل الحد الأقصى إلى 6 (آخر index في 7 أرقام)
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

  Future<void> verifyCode() async {
    String enteredCode = verificationCode.join('');
    print(enteredCode);

    if (enteredCode.isEmpty || enteredCode.length != 7) {
      Get.snackbar(
        "خطأ",
        "يرجى إدخال رمز التحقق المكون من 7 أرقام",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        titleText: Text(
          "خطأ",
          style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 15.sp),
          textDirection: TextDirection.rtl,
        ),
        messageText: Text(
          "يرجى إدخال رمز التحقق المكون من 7 أرقام",
          style: TextStyle(color: Colors.white, fontSize: 13.sp),
          textDirection: TextDirection.rtl,
        ),
      );
      return;
    }
    statusRequest.value = StatusRequest.loading;

    try {
      final response = await http.post(
        Uri.parse("https://wasla.icanforsoftware.com/api/email/verification"),
        body: {
          "user_id": userId.toString(),
          "code": enteredCode,
          "api_password": "AHMED\$2024",
        },
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (responseData["message"] == "Email activated successfully") {
          status = 1;
          Get.snackbar(
            "نجاح",
            "تم تفعيل البريد الإلكتروني بنجاح",
            backgroundColor: Colors.green,
            colorText: Colors.white,
            titleText: Text(
              "نجاح",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 15.sp),
              textDirection: TextDirection.rtl,
            ),
            messageText: Text(
              "تم تفعيل البريد الإلكتروني بنجاح",
              style: TextStyle(color: Colors.white, fontSize: 13.sp),
              textDirection: TextDirection.rtl,
            ),
          );
          statusRequest.value = StatusRequest.none;
        }
      } else if (response.statusCode == 400) {
        if (responseData["message"] == "Invalid verification code") {
          Get.snackbar(
            "خطأ",
            "رمز التحقق غير صحيح",
            backgroundColor: Colors.red,
            colorText: Colors.white,
            titleText: Text(
              "خطأ",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 15.sp),
              textDirection: TextDirection.rtl,
            ),
            messageText: Text(
              "رمز التحقق غير صحيح",
              style: TextStyle(color: Colors.white, fontSize: 13.sp),
              textDirection: TextDirection.rtl,
            ),
          );
          statusRequest.value = StatusRequest.none;
        } else if (responseData["message"] == "User not found") {
          Get.snackbar(
            "خطأ",
            "المستخدم غير موجود",
            backgroundColor: Colors.red,
            colorText: Colors.white,
            titleText: Text(
              "خطأ",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 15.sp),
              textDirection: TextDirection.rtl,
            ),
            messageText: Text(
              "المستخدم غير موجود",
              style: TextStyle(color: Colors.white, fontSize: 13.sp),
              textDirection: TextDirection.rtl,
            ),
          );
          statusRequest.value = StatusRequest.none;
        }
      } else if (response.statusCode == 404) {
        if (responseData["message"] == "User not found") {
          Get.snackbar(
            "خطأ",
            "المستخدم غير موجود",
            backgroundColor: Colors.red,
            colorText: Colors.white,
            titleText: Text(
              "خطأ",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 15.sp),
              textDirection: TextDirection.rtl,
            ),
            messageText: Text(
              "المستخدم غير موجود",
              style: TextStyle(color: Colors.white, fontSize: 13.sp),
              textDirection: TextDirection.rtl,
            ),
          );
          statusRequest.value = StatusRequest.none;
        }
      } else {
        Get.snackbar(
          "خطأ",
          "حدث خطأ غير متوقع",
          backgroundColor: Colors.red,
          colorText: Colors.white,
          titleText: Text(
            "خطأ",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 15.sp),
            textDirection: TextDirection.rtl,
          ),
          messageText: Text(
            "حدث خطأ غير متوقع",
            style: TextStyle(color: Colors.white, fontSize: 13.sp),
            textDirection: TextDirection.rtl,
          ),
        );
        statusRequest.value = StatusRequest.none;
      }
    } catch (e) {
      print("erorr: ${e}");
      Get.snackbar(
        "خطأ",
        "حدث خطأ أثناء الاتصال بالخادم",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        titleText: Text(
          "خطأ",
          style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 15.sp),
          textDirection: TextDirection.rtl,
        ),
        messageText: Text(
          "حدث خطأ أثناء الاتصال بالخادم",
          style: TextStyle(color: Colors.white, fontSize: 13.sp),
          textDirection: TextDirection.rtl,
        ),
      );
      statusRequest.value = StatusRequest.none;
    }
    update();
  }

  void requestNewCode() async {
    if (canRequestNewCode) {
      statusRequest.value = StatusRequest.loading;

      try {
        // Sending a POST request to the server
        final response = await http.post(
          Uri.parse("https://wasla.icanforsoftware.com/api/resend/code"),
          body: {
            "api_password": "AHMED\$2024",
            "email": user_email,
          },
        );

        // Decoding the response body
        final responseData = json.decode(response.body);

        if (response.statusCode == 200) {
          if (responseData["message"] ==
              "تم إرسال رمز التأكيد مرة أخرى بنجاح") {
            remainingTime = 300;
            canRequestNewCode = false;
            startTimer();
            Get.snackbar(
              "نجاح",
              "تم إرسال رمز تحقق جديد إلى بريدك الإلكتروني.",
              backgroundColor: Colors.green,
              colorText: Colors.white,
              titleText: Text(
                "نجاح",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 15.sp),
                textDirection: TextDirection.rtl,
              ),
              messageText: Text(
                "تم إرسال رمز تحقق جديد إلى بريدك الإلكتروني.",
                style: TextStyle(color: Colors.white, fontSize: 13.sp),
                textDirection: TextDirection.rtl,
              ),
            );
          }
        } else if (response.statusCode == 422) {
          if (responseData["message"] == "Validation Error" &&
              responseData["errors"] != null &&
              responseData["errors"]["email"] != null) {
            Get.snackbar(
              "خطأ",
              responseData["errors"]["email"][0],
              backgroundColor: Colors.red,
              colorText: Colors.white,
              titleText: Text(
                "خطأ",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 15.sp),
                textDirection: TextDirection.rtl,
              ),
              messageText: Text(
                responseData["errors"]["email"][0],
                style: TextStyle(color: Colors.white, fontSize: 13.sp),
                textDirection: TextDirection.rtl,
              ),
            );
          }
        } else {
          Get.snackbar(
            "خطأ",
            "حدث خطأ غير متوقع أثناء إرسال الطلب",
            backgroundColor: Colors.red,
            colorText: Colors.white,
            titleText: Text(
              "خطأ",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 15.sp),
              textDirection: TextDirection.rtl,
            ),
            messageText: Text(
              "حدث خطأ غير متوقع أثناء إرسال الطلب",
              style: TextStyle(color: Colors.white, fontSize: 13.sp),
              textDirection: TextDirection.rtl,
            ),
          );
        }
      } catch (e) {
        print("Error: $e");
        Get.snackbar(
          "خطأ",
          "حدث خطأ أثناء الاتصال بالخادم",
          backgroundColor: Colors.red,
          colorText: Colors.white,
          titleText: Text(
            "خطأ",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 15.sp),
            textDirection: TextDirection.rtl,
          ),
          messageText: Text(
            "حدث خطأ أثناء الاتصال بالخادم",
            style: TextStyle(color: Colors.white, fontSize: 13.sp),
            textDirection: TextDirection.rtl,
          ),
        );
      }
      statusRequest.value = StatusRequest.none;
    }
  }

  @override
  void onClose() {
    timer?.cancel();
    super.onClose();
  }
}
