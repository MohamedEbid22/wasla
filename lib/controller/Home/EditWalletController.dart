import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waslaa/controller/Home/ShowWalletController.dart';
import 'package:waslaa/core/function/showSnackbar.dart';

class EditWalletController extends GetxController {
  ShowWalletController controller = Get.put(ShowWalletController());

  var selectedPaymentType = ''.obs;
  var isLoading = false.obs;
  TextEditingController nameController = TextEditingController();
  TextEditingController vaultNoController = TextEditingController();
  TextEditingController bankAccountController = TextEditingController();
  TextEditingController bankNameController = TextEditingController();
  TextEditingController UserbankAccountController = TextEditingController();
  TextEditingController instpayController = TextEditingController();

  var paymentTypes = [].obs;

  // تحميل أنواع الدفع من API
  Future<void> fetchPaymentTypes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';

    final response = await http.get(
      Uri.parse(
          "https://wasla.icanforsoftware.com/api/paymnet/Getway?api_password=AHMED\$2024"),
      headers: {
        "Authorization": "Bearer $token",
        "Accept": "application/json",
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      List<Map<String, dynamic>> wallets = data["data"]["wallet"] != null
          ? List<Map<String, dynamic>>.from(data["data"]["wallet"])
          : [];

      List<Map<String, dynamic>> banks = data["data"]["account_bank"] != null
          ? List<Map<String, dynamic>>.from(data["data"]["account_bank"])
          : [];

      paymentTypes.value = [...wallets, ...banks];
      var id = Get.arguments['paymentGetwayId'].toString();
      if (paymentTypes.isNotEmpty) {
        selectedPaymentType.value = id;
        print(id);
      }
    } else {
      showSnackbar("خطأ", "فشل في تحميل أنواع الدفع (${response.statusCode})");
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchPaymentTypes();
  }

  Future<void> editVault(int vaultId) async {
    isLoading.value = true;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';
    String apiUrl =
        "https://wasla.icanforsoftware.com/api/edite/vaultes?api_password=AHMED\$2024";

    Map<String, String> headers = {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    };

    Map<String, dynamic> body = {
      "id": Get.arguments['vaultId'],
      "paymnet_getway_id": selectedPaymentType.value,
      "name": nameController.text,
      "vault_no":
          selectedPaymentType.value == "1" || selectedPaymentType.value == "2"
              ? vaultNoController.text
              : "",
      "bank_account":
          selectedPaymentType.value == "3" ? bankAccountController.text : "",
      "bank_name": bankNameController.text,
      "account_username": UserbankAccountController.text,
    };

    try {
      var response = await http.post(
        Uri.parse(apiUrl),
        headers: headers,
        body: jsonEncode(body),
      );

      isLoading.value = false;

      if (response.statusCode == 200) {
        await controller.fetchVaults();
        Get.back();
        showSnackbar("نجاح", "تم تعديل المحفظة بنجاح", isSuccess: true);
      } else {
        var errorData = jsonDecode(response.body);
        String errorMessage = "فشل تعديل المحفظة";

        if (errorData['errors'] != null) {
          if (errorData['errors']['vault_no'] != null) {
            errorMessage = "رقم المحفظة مستخدم بالفعل.";
          } else if (errorData['errors']['name'] != null) {
            errorMessage = "اسم المحفظة مستخدم بالفعل.";
          }
        }

        showSnackbar("خطأ", errorMessage);
      }
    } catch (e) {
      isLoading.value = false;
      showSnackbar("خطأ", "حدث خطأ أثناء التعديل: $e");
    }
  }
}
