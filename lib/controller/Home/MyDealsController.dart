import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MyDealsController extends GetxController {
  var isLoading = true.obs;
  var projects = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchDeals(); // تحميل البيانات عند تشغيل الكنترولر
  }

  Future<void> fetchDeals() async {
    isLoading.value = true; // تعيين حالة التحميل قبل البدء

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        Get.snackbar("خطأ", "يرجى تسجيل الدخول مرة أخرى.");
        return;
      }

      const String apiUrl =
          "https://wasla.icanforsoftware.com/api/my-deals?api_password=AHMED\$2024";

      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        try {
          var data = json.decode(response.body);

          if (data is Map<String, dynamic> && data['data']?['deals'] != null) {
            var deals = data['data']['deals'];

            if (deals is List) {
              // إذا كانت البيانات بالفعل قائمة
              projects.value = List<Map<String, dynamic>>.from(deals);
            } else if (deals is Map<String, dynamic>) {
              // إذا كانت البيانات خريطة تحتوي على مفاتيح رقمية، تحويلها إلى قائمة
              projects.value =
                  deals.values.map((e) => e as Map<String, dynamic>).toList();
            } else {
              Get.snackbar("خطأ", "البيانات المستلمة غير متوقعة.");
            }
          } else {
            Get.snackbar("خطأ", "البيانات المستلمة غير صحيحة.");
          }
        } catch (e) {
          Get.snackbar("خطأ", "تعذر تحليل البيانات المستلمة.");
        }
      } else {
        Get.snackbar("خطأ ${response.statusCode}",
            "فشل تحميل المشاريع: ${response.reasonPhrase}");
      }
    } catch (e) {
      Get.snackbar("خطأ", "حدث خطأ أثناء جلب البيانات: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> actionOnDeal(int dealId, int status) async {
    isLoading.value = true; // Set loading state before starting

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        Get.snackbar("خطأ", "يرجى تسجيل الدخول مرة أخرى.");
        return;
      }

      const String apiUrl =
          "https://wasla.icanforsoftware.com/api/action-on-deal?api_password=AHMED\$2024";

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'deal_id': dealId,
          'status': status,
        }),
      );

      if (response.statusCode == 201) {
        var responseData = json.decode(response.body);
        await fetchDeals();
        Get.back();
        Get.snackbar("نجاح", responseData['message']);
        // Optionally, refresh the deals list after action
      } else {
        Get.snackbar("خطأ ${response.statusCode}",
            "فشل تنفيذ الإجراء: ${response.reasonPhrase}");
      }
    } catch (e) {
      Get.snackbar("خطأ", "حدث خطأ أثناء تنفيذ الإجراء: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
