import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waslaa/Routes.dart'; // تأكد من أن هذا يشير إلى ملف التوجيه الخاص بك
import 'package:waslaa/controller/Home/NotificationsController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:get/get.dart'; // ضروري لـ Get.toNamed

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("🔙 إشعار وارد في الخلفية!");
  print(" العنوان: ${message.notification?.title}");
  print(" المحتوى: ${message.notification?.body}");
  print(" بيانات إضافية: ${message.data}");
  // لا يمكن استخدام Get.toNamed هنا لأنه خارج context
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await initializeDateFormatting('ar_EG', null);
  Get.put(NotificationsController());

  // تعيين الـ background handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  final prefs = await SharedPreferences.getInstance();
  final bool isOnboardingCompleted =
      prefs.getBool('isOnboardingCompleted') ?? false;
  final bool isLoginCompleted = prefs.getBool('isLoginCompleted') ?? false;

  runApp(MyApp(
    isOnboardingCompleted: isOnboardingCompleted,
    isLoginCompleted: isLoginCompleted,
  ));
}

class MyApp extends StatefulWidget {
  final bool isOnboardingCompleted;
  final bool isLoginCompleted;

  const MyApp({
    super.key,
    required this.isOnboardingCompleted,
    required this.isLoginCompleted,
  });

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  @override
  void initState() {
    super.initState();
    _setupFirebaseMessaging();
  }

  /// إعداد Firebase Messaging واستقبال الإشعارات
  void _setupFirebaseMessaging() async {
    NotificationSettings settings =
        await _firebaseMessaging.requestPermission();
    print("📢 حالة الإذن بالإشعارات: ${settings.authorizationStatus}");

    // الحصول على الـ Token
    String? token = await _firebaseMessaging.getToken();
    print("🔑 FCM_Token: $token");

    SharedPreferences FCM = await SharedPreferences.getInstance();
    await FCM.setString('fcm_token', token!);

    // استقبال الرسائل أثناء فتح التطبيق
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("📨 رسالة جديدة أثناء تشغيل التطبيق!");
      print(" العنوان: ${message.notification?.title}");
      print(" المحتوى: ${message.notification?.body}");
      print(" بيانات إضافية: ${message.data}");
      _showNotification(message);
    });

    // استقبال الرسائل عندما يتم فتح التطبيق من خلال النقر على الإشعار
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("📲 تم فتح التطبيق عبر الإشعار!");
      print(" العنوان: ${message.notification?.title}");
      print(" المحتوى: ${message.notification?.body}");
      print(" بيانات إضافية: ${message.data}");

      // التوجيه إلى NotificationsPage
      Get.toNamed("/NotificationsPage");
    });

    // معالجة الحالة عندما يتم فتح التطبيق مباشرة من إشعار مغلق
    RemoteMessage? initialMessage =
        await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      print("📥 فتح التطبيق من إشعار مغلق مسبقًا!");
      Get.toNamed("/NotificationsPage");
    }
  }

  /// وظيفة عرض الإشعار محليًا عند استقباله
  void _showNotification(RemoteMessage message) async {
    print("🔔 عرض الإشعار محليًا!");
    // يمكنك لاحقًا إضافة كود عرض إشعار محلي باستخدام flutter_local_notifications
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      builder: (context, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Waslaa App',
          theme: ThemeData(
            primaryColor: AppColors.primaryColor,
            scaffoldBackgroundColor: Colors.white,
            fontFamily: 'Tajawal',
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              elevation: 0,
              iconTheme: IconThemeData(
                color: AppColors.primaryColor,
              ),
            ),
          ),
          initialRoute: '/SplashScreen',
          getPages: routes,
        );
      },
    );
  }
}
