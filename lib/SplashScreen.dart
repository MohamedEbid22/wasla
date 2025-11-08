import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // إعداد الأنيميشن
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    // الانتقال للصفحة المناسبة
    _navigateToNextPage();
  }

  Future<void> _navigateToNextPage() async {
    final prefs = await SharedPreferences.getInstance();
    final bool isOnboardingCompleted =
        prefs.getBool('isOnboardingCompleted') ?? false;
    final bool isLoginCompleted = prefs.getBool('isLoginCompleted') ?? false;

    await Future.delayed(const Duration(seconds: 2)); // تأخير لمدة 2 ثانية

    if (!isOnboardingCompleted) {
      Get.offNamed('/'); // فتح OnboardingPage
    } else if (!isLoginCompleted) {
      Get.offNamed('/LoginScreen'); // فتح LoginScreen
    } else {
      Get.offNamed('/HomeScreen'); // فتح الصفحة الرئيسية
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: ScaleTransition(
          scale: _animation,
          child: Image.asset(
            'assets/images/waslsicon.png',
            width: 120.w,
            height: 100.h,
          ),
        ),
      ),
    );
  }
}
