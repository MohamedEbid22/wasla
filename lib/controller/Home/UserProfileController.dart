import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class UserprofileController extends GetxController {
  var profileImage = ''.obs;
  var token = ''.obs;
  var userName = ''.obs;
  var userEmail = ''.obs;
  var userType = ''.obs;
  var typeuser = 0.obs;
  var typeuserjop = 'لايوجد'.obs;
  var isLoading = false.obs;
  var ratingAverage = "0.0".obs;
  var fullStars = 0.obs;
  var halfStars = 0.obs;
  var emptyStars = 5.obs;
  var country = ''.obs;
  var city = ''.obs;
  var phone = ''.obs;
  var address = ''.obs;
  var age = ''.obs;
  var gender = ''.obs;
  var introduction = ''.obs;
  var specialization = ''.obs;
  var jobTitle = ''.obs;
  var verification = 0.obs;
  var skills = <Map<String, dynamic>>[].obs;
  var projects = [].obs;
  var Myskills = <Map<String, dynamic>>[].obs;
  var selectedSkillsIds = <int>[].obs;

  int user_id = 0;

  @override
  void onInit() {
    super.onInit();
    // تأكد من أن Get.arguments يحتوي على قيمة صحيحة
    if (Get.arguments != null && Get.arguments is int) {
      user_id = Get.arguments as int;
      print("User ID: $user_id");
      fetchUserProfile(
          user_id.toString()); // جلب البيانات مباشرة عند فتح الصفحة
    } else {
      print("Error: User ID is missing or invalid.");
    }
  }

  Future<void> fetchUserProfile(String userId) async {
    const String apiPassword = "AHMED\$2024";
    final String apiUrl =
        "https://wasla.icanforsoftware.com/api/freelancer/profile/$userId?api_password=$apiPassword";

    if (isLoading.value) return; // منع تنفيذ الطلب أكثر من مرة في نفس الوقت

    try {
      isLoading.value = true;
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['data'] != null) {
          var userData = data['data']['user'] ?? {};
          var personalData = data['data']['personalData'] ?? {};
          userName.value = userData['name']?.toString() ?? '';
          userEmail.value = userData['email']?.toString() ?? '';
          typeuserjop.value = userData['type']?.toString() ?? '';
          country.value = personalData['country']?.toString() ?? '';
          city.value = personalData['city']?.toString() ?? '';
          phone.value = personalData['phone']?.toString() ?? '';
          address.value = personalData['address']?.toString() ?? '';
          age.value = personalData['age']?.toString() ?? '';
          gender.value = personalData['gender']?.toString() ?? '';
          introduction.value = personalData['interduction']?.toString() ?? '';
          specialization.value =
              personalData['specialization']?.toString() ?? '';
          jobTitle.value = personalData['jobTitle']?.toString() ?? '';
          profileImage.value = personalData['profile_image']?.toString() ?? '';
          verification.value = data['data']['verification'] ?? 0;
          print(verification);

          print(data['data']);

          Myskills.assignAll(
            List<Map<String, dynamic>>.from(
              (data['data']['skills'] ?? []).map((skill) => {
                    'id': skill['id'],
                    'name': skill['name'],
                  }),
            ),
          );

          selectedSkillsIds.value =
              Myskills.where((skill) => skill['id'] is int)
                  .map<int>((skill) => skill['id'] as int)
                  .toList();

          projects.assignAll(data['data']['projectsData'] ?? []);

          ratingAverage.value = userData['average_rating']?.toString() ?? '0.0';
          fullStars.value = userData['stars']?['full'] ?? 0;
          halfStars.value = userData['stars']?['half'] ?? 0;
          emptyStars.value = userData['stars']?['empty'] ?? 5;
        } else {
          print("Error: No user data found.");
          Get.snackbar("خطأ", "لم يتم العثور على بيانات المستخدم.");
        }
      } else {
        print(
            "فشل في جلب بيانات المستخدم: ${response.statusCode} - ${response.body}");
        Get.snackbar("خطأ", "حدث خطأ أثناء تحميل البيانات.");
      }
    } catch (e) {
      print("خطأ في جلب بيانات المستخدم: $e");
      Get.snackbar("خطأ", "حدث خطأ أثناء تحميل البيانات.");
    } finally {
      isLoading.value = false; // إيقاف حالة التحميل بعد الانتهاء
    }
  }
}
