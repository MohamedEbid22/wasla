import 'dart:convert';
import 'dart:io';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class VerificationController extends GetxController {
  var phoneNumber = "".obs;
  var verificationCode = "".obs;
  var profileImage = Rxn<File>();
  var frontIDImage = Rxn<File>();
  var backIDImage = Rxn<File>();
  var isButtonEnabled = true.obs;
  var isLoading = false.obs; // إضافة متغير للحالة
  var token = "".obs;
  var phone_verification =
      0.obs; // 0: لا يوجد تحقق, 1: تم التحقق, 2: جاري التحقق
  var identity_verification = 0.obs; // 0: لا يوجد تحقق, 1: تم التحقق
  var isCodeVisible = false.obs; // إضافة متغير لتحديد ظهور كود التوثيق

  @override
  void onInit() {
    super.onInit();
    final Map<String, dynamic> args = Get.arguments;

    identity_verification = args["identity_verification"];
    phone_verification = args["phone_verification"];
    fetchVerificationDatatwo();
    print("++++++++++++++++");
    print(phoneNumber);
    print("++++++++++++++++");
  }

  Future<void> fetchVerificationData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token.value = prefs.getString('token') ?? '';
    try {
      final response = await http.get(
        Uri.parse(
            'https://wasla.icanforsoftware.com/api/phone/verificatin?api_password=AHMED\$2024'),
        headers: {
          HttpHeaders.authorizationHeader: 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        phoneNumber.value = jsonData['data']['data']['wasla_phone'];
        verificationCode.value = jsonData['data']['data']['phone_code'];
        phoneVerificationData();
        phone_verification.value = 2;
      } else {
        _showSnackbar("خطأ", "فشل في جلب البيانات", isError: true);
      }
    } catch (e) {
      _showSnackbar("خطأ", "حدث خطأ: $e", isError: true);
    }
  }

  Future<void> fetchVerificationDatatwo() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token.value = prefs.getString('token') ?? '';
    try {
      final response = await http.get(
        Uri.parse(
            'https://wasla.icanforsoftware.com/api/phone/verificatin?api_password=AHMED\$2024'),
        headers: {
          HttpHeaders.authorizationHeader: 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        phoneNumber.value = jsonData['data']['data']['wasla_phone'];
        verificationCode.value = jsonData['data']['data']['phone_code'];
      } else {
        _showSnackbar("خطأ", "فشل في جلب البيانات", isError: true);
      }
    } catch (e) {
      _showSnackbar("خطأ", "حدث خطأ: $e", isError: true);
    }
  }

  Future<void> phoneVerificationData() async {
    isLoading.value = true;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token.value = prefs.getString('token') ?? '';
    try {
      final response = await http.get(
        Uri.parse(
            'https://wasla.icanforsoftware.com/api/phone/verification/request?api_password=AHMED\$2024'),
        headers: {
          HttpHeaders.authorizationHeader: 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        isCodeVisible.value = true;
      } else {
        _showSnackbar("خطأ", "فشل في جلب البيانات", isError: true);
      }
    } catch (e) {
      _showSnackbar("خطأ", "حدث خطأ: $e", isError: true);
    }
    isLoading.value = false; // إنهاء التحميل
  }

  void disableButton() {
    isButtonEnabled.value = false;
    Future.delayed(Duration(hours: 48), () {
      isButtonEnabled.value = true;
    });
  }

  Future<void> pickProfileImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      profileImage.value = File(pickedFile.path);
      _showSnackbar("نجاح", "تم التقاط الصورة الشخصية بنجاح");
    }
  }

  Future<void> pickFrontIDImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      frontIDImage.value = File(pickedFile.path);
      _showSnackbar("نجاح", "تم رفع صورة البطاقة - الوجه");
    }
  }

  Future<void> pickBackIDImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      backIDImage.value = File(pickedFile.path);
      _showSnackbar("نجاح", "تم رفع صورة البطاقة - الظهر");
    }
  }

  Future<void> uploadIdentityVerification() async {
    isLoading.value = true;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token.value = prefs.getString('token') ?? '';

    if (profileImage.value == null ||
        frontIDImage.value == null ||
        backIDImage.value == null) {
      _showSnackbar("خطأ", "يجب رفع جميع الصور قبل إرسال الطلب", isError: true);
      return;
    }

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
            'https://wasla.icanforsoftware.com/api/identity/verificatin?api_password=AHMED\$2024'),
      );

      request.headers[HttpHeaders.authorizationHeader] = 'Bearer $token';

      request.files.add(await http.MultipartFile.fromPath(
          'user_image', profileImage.value!.path));
      request.files.add(await http.MultipartFile.fromPath(
          'identity_face', frontIDImage.value!.path));
      request.files.add(await http.MultipartFile.fromPath(
          'identity_back', backIDImage.value!.path));

      var response = await request.send();

      if (response.statusCode == 200) {
        identity_verification.value = 2;
        _showSnackbar(
            "نجاح", "تم إرسال طلب التوثيق بنجاح. سيتم مراجعته خلال 24 ساعة.");
      } else {
        _showSnackbar(
            "خطأ", "فشل إرسال الطلب. تأكد من صحة البيانات وحاول مرة أخرى.",
            isError: true);
      }
    } catch (e) {
      _showSnackbar("خطأ", "حدث خطأ أثناء رفع الصور: $e", isError: true);
    }
    isLoading.value = false; // إنهاء التحميل
  }

  void _showSnackbar(String title, String message, {bool isError = false}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isError ? Colors.red : Colors.green,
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
