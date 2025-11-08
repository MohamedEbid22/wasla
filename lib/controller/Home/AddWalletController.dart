// lib/controller/Wallet/add_wallet_controller.dart
import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waslaa/controller/Home/ShowWalletController.dart';
import 'package:waslaa/core/function/showSnackbar.dart';

class AddWalletController extends GetxController {
  ShowWalletController controller = Get.put(ShowWalletController());

  var selectedPaymentType = ''.obs;
  var paymentTypes = [].obs;
  var name = ''.obs;
  var vaultNo = ''.obs;
  var bankAccount = ''.obs;
  var bankName = ''.obs;
  var accountHolderName = ''.obs;
  var instapayNo = ''.obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPaymentTypes();
  }

  Future<void> fetchPaymentTypes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';

    isLoading.value = true;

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

      final wallets = data["data"]["wallet"] as List;
      final banks = data["data"]["account_bank"] as List;

      final allPaymentTypes = [...wallets, ...banks];

      paymentTypes.value = allPaymentTypes;
    } else {
      showSnackbar("خطأ", "فشل في تحميل أنواع الدفع (${response.statusCode})");
    }

    isLoading.value = false;
  }

  Future<void> addVault() async {
    if (selectedPaymentType.value.isEmpty) {
      showSnackbar("خطأ", "من فضلك اختر نوع المحفظة");
      return;
    }
    if (name.value.isEmpty) {
      showSnackbar("خطأ", "من فضلك أدخل اسم المحفظة");
      return;
    }

    // تحقق من الحقول المطلوبة لكل نوع دفع
    switch (selectedPaymentType.value) {
      case '1': // انستاباي
        if (instapayNo.value.isEmpty) {
          showSnackbar("خطأ", "من فضلك أدخل رقم انستاباي");
          return;
        }
        break;
      case '2': // رقم المحفظة
        if (vaultNo.value.isEmpty) {
          showSnackbar("خطأ", "من فضلك أدخل رقم المحفظة");
          return;
        }
        break;
      case '3': // الحساب البنكي
        if (bankName.value.isEmpty) {
          showSnackbar("خطأ", "من فضلك أدخل اسم البنك");
          return;
        }
        if (accountHolderName.value.isEmpty) {
          showSnackbar("خطأ", "من فضلك أدخل اسم صاحب الحساب");
          return;
        }
        if (bankAccount.value.isEmpty) {
          showSnackbar("خطأ", "من فضلك أدخل رقم الحساب البنكي");
          return;
        }
        break;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';

    isLoading.value = true;

    // بناء بيانات الطلب حسب نوع الدفع
    Map<String, String> body = {
      "paymnet_getway_id": selectedPaymentType.value,
      "name": name.value,
      "vault_no": '',
      "bank_account": '',
      "bank_name": '',
      "account_username": '',
    };

    if (selectedPaymentType.value == '1') {
      body["vault_no"] = instapayNo.value;
    } else if (selectedPaymentType.value == '2') {
      body["vault_no"] = vaultNo.value;
    } else if (selectedPaymentType.value == '3') {
      body["bank_account"] = bankAccount.value;
      body["bank_name"] = bankName.value;
      body["account_usernames"] = accountHolderName.value;
    }

    final response = await http.post(
      Uri.parse(
          "https://wasla.icanforsoftware.com/api/add/vaultes?api_password=AHMED\$2024"),
      headers: {
        "Authorization": "Bearer $token",
        "Accept": "application/json",
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body: body,
    );

    if (response.statusCode == 201) {
      await controller.fetchVaults();
      Get.back();
      showSnackbar("نجاح", "تم إضافة المحفظة بنجاح", isSuccess: true);
    } else {
      showSnackbar("خطأ", "فشل في إضافة المحفظة (${response.statusCode})");
    }
    isLoading.value = false;
  }
}
