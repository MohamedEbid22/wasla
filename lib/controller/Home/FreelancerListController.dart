import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class FreelancerListController extends GetxController {
  var freelancers = <Map<String, dynamic>>[].obs; // قائمة المستقلين
  var isLoading = true.obs; // حالة التحميل
  var searchQuery = ''.obs; // قيمة البحث المدخلة من المستخدم

  @override
  void onInit() {
    fetchFreelancers();
    super.onInit();
  }

  Future<void> fetchFreelancers() async {
    try {
      isLoading.value = true;
      final response = await http.get(
        Uri.parse(
            'https://wasla.icanforsoftware.com/api/freelancers?api_password=AHMED\$2024'),
      );

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        var freelancerData = jsonData['data']['freelancer_data'];

        freelancers.assignAll(freelancerData.map<Map<String, dynamic>>((item) {
          return {
            'id': item['id'],
            'name': item['name'],
            'rating': item['average_rating'],
            'stars': item['stars'],
            'full': item['stars']['full'],
            'half': item['stars']['half'],
            'empty': item['stars']['empty'],
            'image': item['profile_image'],
            'specialization': item['specialization'],
            'jobTitle': item['jobTitle'],
          };
        }).toList());
      }
    } catch (e) {
      print('Error fetching data: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
