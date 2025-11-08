import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Alldealsoffercontroller extends GetxController {
  var isLoading = false.obs;
  var projectData = {}.obs;
  Future<void> fetchDealDetails(int dealId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';

    isLoading.value = true;

    try {
      var response = await http.get(
        Uri.parse(
            'https://wasla.icanforsoftware.com/api/deal/info/$dealId?api_password=AHMED\$2024'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        projectData.value = data['data'];
      } else {
        Get.snackbar('خطأ', 'فشل تحميل البيانات');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء الاتصال');
    } finally {
      isLoading.value = false;
    }
  }
}
