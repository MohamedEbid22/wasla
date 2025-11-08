import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waslaa/core/function/showSnackbar.dart';

class ShowWalletController extends GetxController {
  var vaults = [].obs; // قائمة المحافظ المسجلة
  var token = "".obs;
  RxDouble netAmount = 0.0.obs; // المبلغ بعد الخصم

  var isLoading = false.obs; // متغير للتحكم في حالة التحميل

  @override
  void onInit() {
    super.onInit();
    loadTokenAndFetchData();
  }

  Future<void> loadTokenAndFetchData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token.value = prefs.getString('token') ?? '';

    print("Token from SharedPreferences: ${token.value}");

    if (token.value.isNotEmpty) {
      fetchVaults();
    } else {
      showSnackbar("خطأ", "التوكن غير موجود، يُرجى تسجيل الدخول مجددًا");
    }
  }

  Future<void> fetchVaults() async {
    isLoading.value = true;
    try {
      final response = await http.get(
        Uri.parse(
            "https://wasla.icanforsoftware.com/api/my/wallets?api_password=AHMED\$2024"),
        headers: {
          "Authorization": "Bearer ${token.value}",
          "Accept": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print(data); // للتأكد من شكل الداتا

        var vaultsData = data["data"]["vaults"];

        if (vaultsData is List) {
          // تحويل كل عنصر إلى Map والتأكد إنه Map فعلاً
          vaults.value = vaultsData
              .where((v) => v is Map<String, dynamic>)
              .map((v) => v as Map<String, dynamic>)
              .toList();
        } else {
          vaults.value = [];
        }

        print(vaults.value);
      } else {
        showSnackbar("خطأ", "فشل تحميل البيانات (${response.statusCode})");
      }
    } catch (e) {
      showSnackbar("خطأ", "حدث خطأ أثناء جلب البيانات: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<double?> fetchAvailableBalance() async {
    try {
      final response = await http.get(
        Uri.parse(
            "https://wasla.icanforsoftware.com/api/my-balance?api_password=AHMED\$2024"),
        headers: {
          "Authorization": "Bearer ${token.value}",
          "Accept": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return double.tryParse(data["data"]["balance"]["available_balance"]);
      } else {
        showSnackbar("خطأ", "فشل تحميل الرصيد (${response.statusCode})");
      }
    } catch (e) {
      showSnackbar("خطأ", "حدث خطأ أثناء تحميل الرصيد: $e");
    }
    return null;
  }

  Future<void> sendWithdrawRequest(
      int walletId, double amount, double tax) async {
    isLoading.value = true;
    try {
      final response = await http.post(
        Uri.parse(
            "https://wasla.icanforsoftware.com/api/withdraw/request?api_password=AHMED\$2024"),
        headers: {
          "Authorization": "Bearer ${token.value}",
          "Accept": "application/json",
        },
        body: {
          "user_vault_id": walletId.toString(),
          "amount": amount.toString(),
          "real_amount": (amount - (amount / tax)).toString(),
        },
      );

      if (response.statusCode == 200) {
        showSnackbar("نجاح", "سوف يتم مراجعة طلبك في غضون 24 ساعة",
            isSuccess: true);
        fetchVaults(); // تحديث القائمة
      } else if (response.statusCode == 400) {
        showSnackbar("خطأ", " لديك طلب قيد التنفيذ");
        fetchVaults();
      } else {
        showSnackbar("خطأ", "فشل تنفيذ الطلب (${response.statusCode})");
      }
    } catch (e) {
      showSnackbar("خطأ", "حدث خطأ أثناء تنفيذ الطلب: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> stopWallet(int id) async {
    isLoading.value = true; // بدء التحميل
    try {
      final response = await http.get(
        Uri.parse(
            "https://wasla.icanforsoftware.com/api/stope/wallets/$id?api_password=AHMED\$2024"),
        headers: {
          "Authorization": "Bearer ${token.value}",
          "Accept": "application/json",
        },
      );

      if (response.statusCode == 201) {
        await fetchVaults(); // Refresh the vaults after stopping the wallet
      } else {
        showSnackbar("خطأ", "فشل في إيقاف المحفظة (${response.statusCode})");
      }
    } catch (e) {
      showSnackbar("خطأ", "حدث خطأ أثناء إيقاف المحفظة: $e");
      print("$e");
    } finally {
      isLoading.value = false; // انتهاء التحميل
    }
  }
}
