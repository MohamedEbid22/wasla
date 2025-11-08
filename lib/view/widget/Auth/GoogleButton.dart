import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:app_links/app_links.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waslaa/core/constant/Colors.dart';

class GoogleButton extends StatefulWidget {
  const GoogleButton({super.key});

  @override
  _GoogleButtonState createState() => _GoogleButtonState();
}

class _GoogleButtonState extends State<GoogleButton> {
  final AppLinks _appLinks = AppLinks();

  @override
  void initState() {
    super.initState();
    _initAppLinks();
  }

  Future<void> _initAppLinks() async {
    try {
      final initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) {
        _handleRedirect(Uri.parse(initialLink.toString()));
      }

      _appLinks.uriLinkStream.listen((Uri link) {
        _handleRedirect(link);
      });
    } on PlatformException catch (e) {
      print('Error while getting initial link: $e');
    } catch (e) {
      print('Error: $e');
    }
  }

  void _handleRedirect(Uri uri) async {
    final token = uri.queryParameters['token'];
    final email = uri.queryParameters['email'];
    final name = uri.queryParameters['name'];
    final type = uri.queryParameters['type'];
    final id = uri.queryParameters['id'];

    // عرض شاشة التحميل
    _showLoadingDialog();

    if (token != null) {
      print('Token received: $token');
      print(uri.queryParameters);

      // تخزين البيانات
      _storeToken(token, email, name, id, type);

      // إخفاء شاشة التحميل بعد نجاح العملية
      _hideLoadingDialog();

      // عرض Snackbar عند النجاح
      Get.snackbar(
        "نجاح",
        "تم تسجيل الدخول بنجاح.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        titleText: Text(
          "نجاح",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 15,
          ),
          textDirection: TextDirection.rtl,
        ),
        messageText: Text(
          "تم تسجيل الدخول بنجاح.",
          style: TextStyle(color: Colors.white, fontSize: 13),
          textDirection: TextDirection.rtl,
        ),
      );

      await Future.delayed(Duration(seconds: 1));
      Get.offAllNamed("/HomeScreen");
    } else {
      // إخفاء شاشة التحميل عند الفشل
      _hideLoadingDialog();

      print('Error: No token found');

      // عرض Snackbar عند الخطأ
      Get.snackbar(
        "خطأ",
        "البريد الإلكتروني غير مسجل.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        titleText: Text(
          "خطأ",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 15,
          ),
          textDirection: TextDirection.rtl,
        ),
        messageText: Text(
          "البريد الإلكتروني غير مسجل.",
          style: TextStyle(color: Colors.white, fontSize: 13),
          textDirection: TextDirection.rtl,
        ),
      );
    }
  }

// وظيفة لعرض شاشة التحميل
  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // منع إغلاق شاشة التحميل عند النقر بالخارج
      builder: (BuildContext context) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SpinKitFadingCircle(
                color: AppColors.primaryColor, // لون اللودينج
                size: 50, // حجم اللودينج
              ),
              SizedBox(height: 20),
              Text(
                'جارٍ التحميل...', // النص بالعربية
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textcolor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

// وظيفة لإخفاء شاشة التحميل
  void _hideLoadingDialog() {
    Navigator.of(context, rootNavigator: true).pop(); // إغلاق شاشة التحميل
  }

  // Save the data in SharedPreferences
  void _storeToken(String token, String? email, String? name, String? id,
      String? type) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setString('userEmail', email ?? '');
    await prefs.setString('userName', name ?? '');
    await prefs.setString('userId', id ?? '');
    await prefs.setString('usertype', type ?? '');

    await prefs.setBool('isLoginCompleted', true);
    print('Stored token and user details in SharedPreferences');
  }

  Future<void> _exchangeCodeForToken(String code) async {
    final response = await http.post(
      Uri.parse('https://waslaa.icanforsoftware.com/api/auth/google/callback'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'code': code, 'api_password': 'AHMED\$2024'}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data['token'];
      print('Token: $token');
    } else {
      print('Error: ${response.statusCode}');
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Error'),
          content: Text('Registration failed. Please try again.'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> loginWithGoogle() async {
    const String googleUrl =
        'https://accounts.google.com/o/oauth2/auth?client_id=194765613327-mvmg85kuvtuk7n420pjv67td4r7ulhab.apps.googleusercontent.com&redirect_uri=https%3A%2F%2Fwaslaa.icanforsoftware.com%2Fapi%2Fauth%2Fgoogle%2Fcallback&scope=openid+profile+email&response_type=code';

    try {
      final Uri url = Uri.parse(googleUrl);
      if (await canLaunch(url.toString())) {
        await launch(url.toString(), forceSafariVC: false, forceWebView: false);
      } else {
        throw 'Could not launch $googleUrl';
      }
    } catch (e) {
      print('Error launching URL: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () async {
        await loginWithGoogle();
      },
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        minimumSize: Size(250.w, 50.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25.r),
        ),
        side: BorderSide(
          color: Colors.grey.shade300,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            'assets/images/google-icon-logo-svgrepo-com.svg',
            height: 24,
            width: 24,
          ),
          SizedBox(width: 10), // مسافة بين الأيقونة والنص
          Text(
            "      متابعة باستخدام Google",
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textcolorhome,
            ),
          ),
        ],
      ),
    );
  }
}
