import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waslaa/view/screen/Home/AllDelasDetailsPage.dart';

class AllDealsController extends GetxController {
  var projects = <Map<String, dynamic>>[].obs;
  var isLoading = true.obs; // إضافة متغير حالة التحميل
  var selectedProject = {}.obs;

  @override
  void onInit() {
    super.onInit();
  }

  Future<void> fetchProjects({required int specializationId}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';

    isLoading.value = true;

    final String apiUrl =
        "https://wasla.icanforsoftware.com/api/specialization/filter/$specializationId?api_password=AHMED\$2024";

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['data'] != null && data['data']['deals'] != null) {
          projects.assignAll(
            data['data']['deals'].map<Map<String, dynamic>>((deal) {
              return {
                'title': deal['name'] ?? 'عنوان المشروع',
                'description': deal['description'] ?? 'لا يوجد وصف',
                'publisher': deal['user_name'] ?? 'غير معروف',
                'date': deal['created_at'] ?? 'غير محدد',
                'id': deal['id'] ?? 'غير محدد',
                'user_id': deal['user_id'] ?? 'غير محدد',
                'user_name': deal['user_name'] ?? 'غير محدد',
                'jobTitle': deal['jobTitle'] ?? 'غير محدد',
                'specialization': deal['specialization'] ?? 'غير محدد',
                'profile_image': deal['profile_image'] ?? 'غير محدد',
                'offers': deal['request_count'] ?? 0,
              };
            }).toList(),
          );
        }
      } else {
        print("فشل في تحميل المشاريع: ${response.statusCode}");
      }
    } catch (e) {
      print("حدث خطأ أثناء جلب البيانات: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void selectProject(int index) {
    selectedProject.value = projects[index];
    Get.to(() => AllDelasDetailsPage());
  }
}
