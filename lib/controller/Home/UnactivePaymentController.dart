import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waslaa/controller/Home/ShowWalletController.dart';

class UnactivePaymentController extends GetxController {
  var vaults = [].obs; // قائمة المحافظ الموقوفة
  var token = "".obs;
  var isLoading = false.obs;
  ShowWalletController controller = Get.put(ShowWalletController());

  @override
  void onInit() {
    super.onInit();
    loadTokenAndFetchData();
  }

  Future<void> loadTokenAndFetchData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token.value = prefs.getString('token') ?? '';

    if (token.value.isNotEmpty) {
      fetchVaults();
    } else {
      Get.snackbar("خطأ", "التوكن غير موجود، يُرجى تسجيل الدخول مجددًا.");
    }
  }

  Future<void> fetchVaults() async {
    isLoading.value = true;
    try {
      final response = await http.get(
        Uri.parse(
            "https://wasla.icanforsoftware.com/api/unactive/wallets?api_password=AHMED\$2024"),
        headers: {
          "Authorization": "Bearer ${token.value}",
          "Accept": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        var vaultsData = data["data"]["vaults"];

        if (vaultsData is List) {
          vaults.value = List.from(vaultsData);
        } else {
          vaults.value = [];
        }
      } else {
        Get.snackbar("خطأ", "فشل تحميل البيانات (${response.statusCode})");
      }
    } catch (e) {
      Get.snackbar("خطأ", "حدث خطأ أثناء جلب البيانات: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> returnWallet(int id) async {
    isLoading.value = true;
    try {
      final response = await http.get(
        Uri.parse(
            "https://wasla.icanforsoftware.com/api/return/wallets/$id?api_password=AHMED\$2024"),
        headers: {
          "Authorization": "Bearer ${token.value}",
          "Accept": "application/json",
        },
      );

      if (response.statusCode == 201) {
        // إعادة تحميل المحافظ بعد النجاح
        fetchVaults();
        controller.fetchVaults();
      } else {
        Get.snackbar(
            "خطأ", "فشل في إعادة تفعيل المحفظة (${response.statusCode})");
      }
    } catch (e) {
      Get.snackbar("خطأ", "حدث خطأ أثناء إعادة تفعيل المحفظة: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
