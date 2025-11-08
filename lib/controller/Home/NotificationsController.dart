import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class NotificationsController extends GetxController {
  var token = ''.obs;
  var userName = ''.obs;
  var userType = ''.obs;
  var typeuser = 0.obs;
  var isLoading = false.obs;
  var selectedFilter = 'الكل'.obs;
  var notifications = <Map<String, dynamic>>[].obs; // قائمة للإشعارات

  Future<void> getUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token.value = prefs.getString('token') ?? '';
    userName.value = prefs.getString('userName') ?? '';
    userType.value = prefs.getString('usertype') ?? '';

    // تحديد نوع المستخدم
    if (userType.value == 'FREALANCER_USER' ||
        userType.value == 'CRAFTSMAN_USER') {
      typeuser.value = 2;
    } else if (userType.value == 'CLIENT_USER') {
      typeuser.value = 1;
    } else {
      typeuser.value = 0;
    }

    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    isLoading.value = true;
    try {
      final response = await http.get(
        Uri.parse(
            "https://wasla.icanforsoftware.com/api/notifications?api_password=AHMED\$2024"),
        headers: {
          'Authorization': 'Bearer ${token.value}',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        notifications.value =
            List<Map<String, dynamic>>.from(data['notifications']);
      } else {}
    } catch (e) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> markAsRead() async {
    try {
      final response = await http.get(
        Uri.parse(
            "https://wasla.icanforsoftware.com/api/mark/all/notifications?api_password=AHMED\$2024"),
        headers: {
          'Authorization': 'Bearer ${token.value}',
        },
      );

      if (response.statusCode == 200) {
        fetchNotifications();
      } else {
        ;
      }
    } catch (e) {
      print('حدث خطأ أثناء إرسال الطلب: $e');
    }
  }

  @override
  void onInit() {
    super.onInit();
    getUserData();
    // جلب الإشعارات عند التهيئة
  }
}
