import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ManualRechargeController extends GetxController {
  final TextEditingController amountController = TextEditingController();
  final TextEditingController methodController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  RxList<Map<String, dynamic>> paymentMethods = <Map<String, dynamic>>[].obs;
  RxBool showPaymentMethods = false.obs;
  RxDouble finalAmount = 0.0.obs;
  Rx<File?> receiptImage = Rx<File?>(null);
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPaymentMethods();
    amountController.addListener(updateFinalAmount);
  }

  Future<void> fetchPaymentMethods() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      final response = await http.get(
        Uri.parse(
            "https://wasla.icanforsoftware.com/api/wasla/get/way?api_password=AHMED\$2024"),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        paymentMethods.value = List<Map<String, dynamic>>.from(
          data['data']['manually'].map((item) => {
                'id': item['id'],
                'name': item['name'],
                'number': item['number'],
                'tax': item['tax'],
              }),
        );
      } else {
        Get.snackbar("خطأ", "فشل في جلب طرق التحويل",
            backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("خطأ", "حدث خطأ أثناء جلب طرق التحويل",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }

  void updateFinalAmount() {
    double amount = double.tryParse(amountController.text) ?? 0.0;
    double tax = 0.0;

    final selectedMethod = paymentMethods
        .firstWhereOrNull((method) => method['name'] == methodController.text);

    if (selectedMethod != null) {
      tax = selectedMethod['tax']?.toDouble() ?? 0.0;
    }

    finalAmount.value = amount - (amount * (tax / 100));
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      receiptImage.value = File(picked.path);
    }
  }

  void submitRechargeRequest() async {
    if (amountController.text.isEmpty ||
        methodController.text.isEmpty ||
        receiptImage.value == null) {
      Get.snackbar("تنبيه", "يرجى تعبئة جميع الحقول ورفع صورة الإيصال",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    isLoading.value = true; // ← Start loading

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      var uri = Uri.parse(
          "https://wasla.icanforsoftware.com/api/manually/recharge/balance?api_password=AHMED\$2024");

      var request = http.MultipartRequest('POST', uri);
      request.headers['Authorization'] = 'Bearer $token';

      final selectedMethod = paymentMethods.firstWhereOrNull(
        (method) => method['name'] == methodController.text,
      );

      if (selectedMethod == null) {
        isLoading.value = false;
        Get.snackbar("خطأ", "يرجى اختيار طريقة دفع صحيحة",
            backgroundColor: Colors.redAccent, colorText: Colors.white);
        return;
      }

      request.fields['cost'] = amountController.text;
      request.fields['real_amount'] = finalAmount.value.toString();
      request.fields['note'] = noteController.text;
      request.fields['getway_id'] = selectedMethod['id'].toString();

      request.files.add(await http.MultipartFile.fromPath(
        'file',
        receiptImage.value!.path,
      ));

      var response = await request.send();
      final responseBody = await response.stream.bytesToString();

      print("Status: ${response.statusCode}");
      print("Response Body: $responseBody");

      if (response.statusCode == 200) {
        final responseData = json.decode(responseBody);
        Get.back();
        Get.snackbar(
            "تم الإرسال", responseData['message'] ?? "تم إرسال الطلب بنجاح",
            backgroundColor: Colors.green, colorText: Colors.white);
      } else {
        Get.snackbar("خطأ", "فشل في إرسال طلب الشحن اليدوي",
            backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("خطأ", "حدث خطأ أثناء إرسال الطلب",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      print("Exception: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
