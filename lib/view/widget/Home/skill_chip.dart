import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SkillChip extends StatelessWidget {
  final Map<String, dynamic> skill;

  const SkillChip({required this.skill});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(
        skill["name"] ?? "",
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
      ),
      backgroundColor:
          const Color.fromARGB(255, 127, 127, 127).withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.r),
      ),
    );
  }
}

class SkillsDisplay extends StatelessWidget {
  final List<Map<String, dynamic>> skills; // قائمة المهارات

  const SkillsDisplay({required this.skills});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.0, // المسافة بين الشيبس
      children: skills.map((skill) => SkillChip(skill: skill)).toList(),
    );
  }
}
