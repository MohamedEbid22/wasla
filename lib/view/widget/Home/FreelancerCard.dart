import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:waslaa/core/constant/Colors.dart';

class FreelancerCard extends StatelessWidget {
  final String name;
  final String profileImage;
  final int rating;
  final int completedProjects;
  final VoidCallback onTap;

  const FreelancerCard({
    required this.name,
    required this.profileImage,
    required this.rating,
    required this.completedProjects,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150.w,
      margin: EdgeInsets.symmetric(horizontal: 10.w),
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30.r),
        ),
        color: const Color.fromARGB(255, 236, 236, 236),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipOval(
                child: profileImage.isEmpty
                    ? Icon(Icons.person, size: 55.w, color: Colors.grey)
                    : Image.network(
                        "https://wasla.icanforsoftware.com/$profileImage",
                        width: 55.w,
                        height: 55.w,
                        fit: BoxFit.cover,
                      ),
              ),
              SizedBox(height: 8.h),
              Text(
                name,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.work_outline, size: 16, color: Colors.grey[700]),
                  SizedBox(width: 4.w),
                  Text(
                    'عدد المشاريع: $completedProjects',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star, color: Colors.amber, size: 16),
                  SizedBox(width: 4.w),
                  Text(rating.toString(), style: TextStyle(fontSize: 12.sp)),
                ],
              ),
              SizedBox(height: 12.h),
              ElevatedButton.icon(
                onPressed: onTap,
                icon: Icon(Icons.arrow_forward, size: 16),
                label: Text(
                  'زيارة الحساب',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
