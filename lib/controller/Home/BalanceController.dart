import 'dart:convert';

import 'package:get/get.dart';
import 'package:flutter/material.dart';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class BalanceController extends GetxController {
  var totalBalance = '0.00'.obs;
  var pendingBalance = '0.00'.obs;
  var availableBalance = '0.00'.obs;
  var transactions = <Map<String, dynamic>>[].obs;
  bool isLoading = false;
  Set<int> expandedTransactionIds = {};

  TextEditingController amountController = TextEditingController();
  String selectedPaymentMethod = ''; // لتخزين الخيار المحدد
  @override
  void onInit() {
    super.onInit();
    fetchBalance();
    fetchTransactions();
  }

  Future<void> fetchBalance() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';

    final response = await http.get(
      Uri.parse(
          'https://wasla.icanforsoftware.com/api/my-balance?api_password=AHMED\$2024'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      var jsonResponse = json.decode(response.body);
      var balanceData = jsonResponse['data']['balance'];

      totalBalance.value = balanceData['total_balance'];
      pendingBalance.value = balanceData['pending_balance'];
      availableBalance.value = balanceData['available_balance'];
    } else {
      Get.snackbar('خطأ', 'تعذر جلب البيانات',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  void addBalance() async {
    String amount = amountController.text.trim();

    if (amount.isEmpty || amount == '0') {
      Get.snackbar('خطأ', 'يجب إدخال مبلغ صحيح أكبر من 0',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    isLoading = true;
    update(); // لتحديث الـ GetBuilder وعرض اللودينج

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var userId = prefs.get('userId');
      userId = (userId is String) ? userId : userId.toString();
      String token = prefs.getString('token') ?? '';
      String gatewayId = '1';

      final response = await http.post(
        Uri.parse(
            'https://wasla.icanforsoftware.com/api/credit?api_password=AHMED\$2024&amount=$amount&user_id=$userId&getway_id=$gatewayId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        var jsonResponse = json.decode(response.body);
        String iframeUrl = jsonResponse['iframe_url'];
        isLoading = true;
        update();
        Get.back();
        Get.toNamed('/payment', arguments: {'iframeUrl': iframeUrl});
      } else {
        Get.snackbar('خطأ', 'حدث خطأ أثناء الشحن',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء العملية: $e',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading = false;
      update(); // أعد التحديث لإخفاء اللودينج
    }
  }

  Future<void> fetchTransactions() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';

    isLoading = true;
    update();

    final response = await http.get(
      Uri.parse(
          'https://wasla.icanforsoftware.com/api/get/user/finance/report?api_password=AHMED\$2024'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    print("Status Code: ${response.statusCode}");
    print("Response Body: ${response.body}");

    if (response.statusCode == 200) {
      var jsonResponse = json.decode(response.body);
      List dataList = [];

      if (jsonResponse['data'] is Map && jsonResponse['data']['data'] is List) {
        dataList = jsonResponse['data']['data'];
      }

      print("✅ عدد المعاملات: ${dataList.length}");

      if (dataList.isNotEmpty) {
        List<Map<String, dynamic>> parsedTransactions = [];

        for (var item in dataList) {
          print("📦 معاملة: $item");

          Map<String, dynamic> transaction = {
            'id': item['id'],
            'type': item['type'],
            'status': item['status'],
            'date': item['date'],
          };

          if (item['type'] == 'withdraw' && item['withdraw_request'] != null) {
            transaction.addAll({
              'amount': item['withdraw_request']['amount'],
              'valut': item['withdraw_request']['valut'],
              'valut_id': item['withdraw_request']['valut_id'],
            });
          } else if (item['type'] == 'recharge' &&
              item['manul_recharge_request'] != null) {
            transaction.addAll({
              'real_amount': item['manul_recharge_request']['real_amount'],
              'amount': item['manul_recharge_request']['amount'],
              'way': item['manul_recharge_request']['way'],
              'file': item['manul_recharge_request']['file'],
            });
          }

          parsedTransactions.add(transaction);
        }

        print("✅ معاملات جاهزة للعرض: ${parsedTransactions.length}");
        transactions.value = parsedTransactions;
      } else {
        transactions.value = [];
        Get.snackbar('معلومة', 'لا توجد بيانات مالية متاحة',
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM);
      }
    } else {
      Get.snackbar('خطأ', 'تعذر جلب البيانات من السيرفر',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM);
    }

    isLoading = false;
    update();
  }
}
