import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waslaa/controller/Onbording/OnbordingController.dart';
import 'package:waslaa/data/model/Onbording/OnbordingModel.dart';

class OnboardingPage extends GetView<OnboardingController> {
  final List<OnboardingPageModel> pages;

  OnboardingPage({Key? key, required this.pages}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(OnboardingController());

    return Scaffold(
      body: Obx(() {
        final currentPage = controller.currentPage.value;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          color: pages[currentPage].bgColor,
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: controller.pageController,
                    itemCount: pages.length,
                    onPageChanged: (index) {
                      controller.currentPage.value = index;
                    },
                    itemBuilder: (context, index) {
                      final _item = pages[index];
                      return Column(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: EdgeInsets.all(32.w),
                              child: Image.asset(_item.image),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Column(
                              children: [
                                Padding(
                                  padding: EdgeInsets.all(16.w),
                                  child: Text(
                                    _item.title,
                                    style: TextStyle(
                                      fontSize: 22.sp,
                                      fontWeight: FontWeight.bold,
                                      color: _item.textColor,
                                    ),
                                  ),
                                ),
                                Container(
                                  constraints: BoxConstraints(maxWidth: 280.w),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 24.w,
                                    vertical: 7.h,
                                  ),
                                  child: Text(
                                    _item.description,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 17.sp,
                                      color: _item.textColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // Page indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: pages.asMap().entries.map((entry) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: controller.currentPage.value == entry.key
                          ? 20.w
                          : 4.w,
                      height: 4.h,
                      margin: EdgeInsets.all(2.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    );
                  }).toList(),
                ),

                // Bottom buttons
                SizedBox(
                  height: 100.h,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () async {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('isOnboardingCompleted', true);
                          await prefs.setBool('isLoginCompleted', true);
                          Get.offAllNamed(
                              '/HomeScreen'); // الانتقال إلى الشاشة الرئيسية
                        },
                        child: Text(
                          "تخطي",
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          if (currentPage == pages.length - 1) {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('isOnboardingCompleted', true);
                            await prefs.setBool('isLoginCompleted', false);
                            Get.offAllNamed(
                                '/LoginScreen'); // الانتقال إلى صفحة تسجيل الدخول
                          } else {
                            controller.nextPage(pages.length);
                          }
                        },
                        child: Text(
                          currentPage == pages.length - 1 ? "إنهاء" : "التالي",
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(
        'isOnboardingCompleted', true); // Save onboarding completion
    await prefs.setBool(
        'isOnboardingCompletedlogin', false); // Reset login completion
  }
}
