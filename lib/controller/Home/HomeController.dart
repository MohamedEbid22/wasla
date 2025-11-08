import 'dart:convert';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:waslaa/Serverkey.dart';
import 'package:waslaa/controller/Home/ProfileOWNPageController.dart';
import 'package:waslaa/view/widget/Home/LoginDialog.dart';

class HomeController extends GetxController {
  TextEditingController searchController = TextEditingController();
  var token = ''.obs;
  var userName = ''.obs;
  var userEmail = ''.obs;
  var userType = ''.obs;
  var typeuser = 0.obs;
  var searchQuery = ''.obs;

  // التخصصات
  var specializations = [].obs;
  var bestFreelancers = <Map<String, dynamic>>[].obs;

  var isLoading = true.obs;

  Future<void> getUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token.value = prefs.getString('token') ?? '';
    userName.value = prefs.getString('userName') ?? '';
    userEmail.value = prefs.getString('userEmail') ?? '';
    userType.value = prefs.getString('usertype') ?? '';

    if (userType.value == 'FREALANCER_USER' ||
        userType.value == 'CRAFTSMAN_USER') {
      typeuser.value = 2;
    } else if (userType.value == 'CLIENT_USER') {
      typeuser.value = 1;
    } else {
      typeuser.value = 0;
    }

    print("Token: ${token.value}");
    print("User Name: ${userName.value}");
    print("User Email: ${userEmail.value}");
    print("User Type: ${userType.value}");
    print("Type User: ${typeuser.value}");

    final profileController = Get.put(ProfileOwnPageController());
    await profileController.getUserData();
  }

  Future<void> fetchSpecializations() async {
    try {
      isLoading(true);
      var url = Uri.parse(
          "https://wasla.icanforsoftware.com/api/specialization?api_password=AHMED\$2024");
      var response = await http.get(url);

      if (response.statusCode == 200) {
        var jsonData = jsonDecode(response.body);
        specializations.value = jsonData["data"]["best_specialization"];
        print("tttt");
      }
    } catch (e) {
      print("Error fetching specializations: $e");
    } finally {
      isLoading(false);
    }
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  void showLoginDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return const LoginDialog(
          text: 'للبدء في المشروع يجب عليك تسجيل الدخول أولاً',
        );
      },
    );
  }

  Future<void> fetchBestFreelancers() async {
    try {
      var url = Uri.parse(
          "https://wasla.icanforsoftware.com/api/best/freelancer?api_password=AHMED\$2024");
      var response = await http.get(url);

      if (response.statusCode == 200) {
        var jsonData = jsonDecode(response.body);
        var freelancers = jsonData["data"]["bestFreelancer"];

        // تحويل القائمة إلى النوع الصحيح
        bestFreelancers.value = List<Map<String, dynamic>>.from(freelancers);

        // يمكنك الآن طباعة بيانات المستقلين بعد التحويل
        for (var freelancer in bestFreelancers) {
          print(
              "Freelancer ID: ${freelancer['id']}, Name: ${freelancer['name']}");
        }
      } else {
        print("Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching best freelancers: $e");
    } finally {
      isLoading(false); // تأكد من تغيير حالة التحميل هنا
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchBestFreelancers();
    getUserData();
    _initializeServerKey();
    fetchSpecializations(); // استدعاء جلب التخصصات عند التشغيل
  }

  Future<void> _initializeServerKey() async {
    final get = get_server_key();
    String server_ke = await get.server_token();
    print("server_ke=${server_ke}");
  }
}
