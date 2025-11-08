import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MyOffersController extends GetxController {
  var isLoading = true.obs;
  var deals = [].obs;

  final String apiUrl =
      'https://wasla.icanforsoftware.com/api/my-deal-request?api_password=AHMED\$2024';

  @override
  void onInit() {
    fetchOffers();
    super.onInit();
  }

  Future<void> fetchOffers() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';
    try {
      isLoading(true);

      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final data = jsonData['data']['deals'];

        if (data is List) {
          deals.value = data;
        } else if (data is Map) {
          deals.value = data.values.toList(); // تحويل الـ Map إلى List
        } else {
          print("Unexpected data type: ${data.runtimeType}");
        }
      } else {
        print("Failed to load deals: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching offers: $e");
    } finally {
      isLoading(false);
    }
  }
}
