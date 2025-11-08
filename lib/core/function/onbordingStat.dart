import 'package:flutter/material.dart';
import 'package:waslaa/data/model/Onbording/OnbordingModel.dart';

// Change void to List<OnboardingPageModel>
List<OnboardingPageModel> Onbordingstat() {
  return [
    OnboardingPageModel(
      title: "مرحباً",
      description: "مرحبًا بكم في تطبيق وصلة، استمتع بتجربة مميزة معنا",
      image: "assets/images/Group 16.png",
      bgColor: Color(0xFF1C3F9B),
      textColor: Colors.white,
    ),
    OnboardingPageModel(
      title: "مقدم الخدمة",
      description: "اكتشف المزايا المذهلة التي يوفرها تطبيق وصلة لمقدمي الخدمة",
      image: "assets/images/Group 16.png",
      bgColor: Color(0xFF1C3F9B),
      textColor: Colors.white,
    ),
    OnboardingPageModel(
      title: "طالب الخدمة",
      description: "اكتشف المزايا المذهلة التي يوفرها تطبيق وصلة طالب الخدمة",
      image: "assets/images/Group 16.png",
      bgColor: Color(0xFF1C3F9B),
      textColor: Colors.white,
    ),
    OnboardingPageModel(
      title: "ابدأ الآن",
      description: "قم بالتسجيل أو تسجيل الدخول لبدء رحلتك معنا بسهولة",
      image: "assets/images/Group 16.png",
      bgColor: Color(0xFF1C3F9B),
      textColor: Colors.white,
    ),
  ];
}
