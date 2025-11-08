import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingController extends GetxController {
  final RxInt currentPage = 0.obs; // Observable for the current page
  final PageController pageController = PageController(initialPage: 0);

  void nextPage(int pageCount) async {
    if (currentPage.value == pageCount - 1) {
      await _completeOnboarding(); // Save onboarding completion
      Get.offAllNamed('/HomeScreen');
    } else {
      pageController.animateToPage(currentPage.value + 1,
          duration: const Duration(milliseconds: 250), curve: Curves.easeInOut);
    }
  }

  void skip() async {
    await _completeOnboarding(); // Save onboarding completion
    Get.offAllNamed('/HomeScreen');
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isOnboardingCompleted', true);
  }
}
