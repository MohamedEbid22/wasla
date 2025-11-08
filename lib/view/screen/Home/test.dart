import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:waslaa/core/constant/Colors.dart';

class Test extends StatelessWidget {
  const Test({super.key});

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Profile Section
            Row(
              children: [
                IconButton(
                  icon: CircleAvatar(
                    radius: 20.r,
                    backgroundColor: AppColors.secondaryColor,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    print("IconButton tapped");
                  },
                ),
                SizedBox(width: 10.w),
                Text(
                  'ضيف',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            // Notifications and Menu
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.notifications,
                    size: 25.sp,
                    color: AppColors.secondaryColor,
                  ),
                  onPressed: () {},
                ),
                IconButton(
                  icon: Icon(
                    Icons.menu,
                    size: 25.sp,
                    color: AppColors.secondaryColor,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              alignment: Alignment.bottomCenter,
              height: 15.h,
              width: double.infinity,
              color: AppColors.primaryColor,
              child: Container(
                height: 15,
                decoration: BoxDecoration(
                  color: Color.fromARGB(255, 255, 255, 255),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.elliptical(
                        MediaQuery.of(context).size.width, 90.0.r),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.0.w, vertical: 15.h),
              child: Column(
                children: [
                  // Search Bar
                  Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: TextField(
                        textAlign: TextAlign.right, // Align text to the right
                        decoration: InputDecoration(
                          hintText: 'ابحث عن خدمة', // Arabic text for the hint
                          hintTextDirection: TextDirection
                              .rtl, // Align hint text for Arabic direction
                          filled: true,
                          fillColor: const Color.fromARGB(255, 236, 236, 236),
                          prefixIcon: Icon(
                            Icons.search,
                            color: AppColors.secondaryColor,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 255, 255, 255),
                            ),
                            borderRadius: BorderRadius.circular(15.r),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25.r),
                          ),
                        ),
                      )),
                  SizedBox(height: 20.h),

                  // Main Button
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        //login
                      },
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                            horizontal: 60.w, vertical: 12.h),
                        backgroundColor: AppColors.primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25.r),
                        ),
                      ),
                      child: Text(
                        'ابدأ مشروعك الآن',
                        style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                    ),
                  ),
                  SizedBox(height: 25.h),

                  // Service Categories
                  Text(
                    'فئات الخدمات',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textcolorhome,
                    ),
                  ),
                  SizedBox(height: 40.h),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                    ),
                    itemCount: services.length,
                    itemBuilder: (context, index) {
                      return _buildServiceTile(
                        services[index]['icon'] as IconData,
                        services[index]['title'] as String,
                        () {
                          // Define what happens when the tile is tapped
                          print('${services[index]['title']} button tapped');
                          // You can also navigate to a new screen or perform any action here
                        },
                      );
                    },
                  ),
                  GestureDetector(
                    onTap: () {
                      //عرض المزيد
                      print("object");
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'المزيد',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textcolorhome,
                          ),
                        ),
                        Icon(
                          Icons.arrow_drop_down_outlined,
                          size: 30.sp,
                          color: const Color.fromARGB(255, 74, 74, 74),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 30.h),

                  // Recommended Freelancers
                  Text(
                    'أفضل المستقلين تقييمًا',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textcolorhome,
                    ),
                  ),
                  SizedBox(height: 40.h),
                  Container(
                    height: 0.25
                        .sh, // الطول يعتمد على نسبة من ارتفاع الشاشة (0.3 تعني 30% من ارتفاع الشاشة)
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: 3,
                      itemBuilder: (context, index) {
                        return _buildFreelancerCard();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceTile(IconData icon, String title, VoidCallback onTap) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: CircleAvatar(
            radius: 30.r,
            backgroundColor: const Color.fromARGB(255, 236, 236, 236),
            child: Icon(
              icon,
              size: 27.sp,
              color: const Color.fromARGB(255, 74, 74, 74),
            ),
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.sp,
            color: AppColors.textcolorhome,
          ),
        ),
      ],
    );
  }

  Widget _buildFreelancerCard() {
    return Container(
      width: 150.w,
      margin: EdgeInsets.symmetric(horizontal: 10.w),
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30.r),
        ),
        color: const Color.fromARGB(255, 236, 236, 236),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipOval(
              child: Image.asset(
                "assets/images/person.png",
                width: 55.w, // Set the desired width
                height: 55.h, // Set the desired height
                fit: BoxFit.cover, // Ensure the image covers the circle
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'محمد عبيد',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Social Media',
              style: TextStyle(fontSize: 12.sp, color: Colors.grey),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.star, color: Colors.amber, size: 16),
                Text('4.5', style: TextStyle(fontSize: 12.sp)),
              ],
            ),
            SizedBox(height: 8.h), // إضافة مساحة بين Row والزر
            ElevatedButton(
              onPressed: () {
                // تنفيذ ما تريده عند الضغط على الزر
                print('زر "زيارة الحساب" تم الضغط عليه');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor, // لون الزر
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ),
              child: Text(
                'زيارة الحساب',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Mocked service categories data
final services = [
  {'icon': Icons.design_services, 'title': 'التصميم الجرافيكي'},
  {'icon': Icons.campaign, 'title': 'التسويق الرقمي'},
  {'icon': Icons.movie, 'title': 'الفيديو والرسوم'},
  {'icon': Icons.code, 'title': 'البرمجة'},
  {'icon': Icons.music_note, 'title': 'الموسيقى والصوت'},
  {'icon': Icons.camera, 'title': 'تصوير المنتجات'},
  {'icon': Icons.design_services, 'title': 'UI/UX تصميم'},
  {'icon': Icons.smart_toy, 'title': 'الذكاء الصناعي'},
  {'icon': Icons.edit, 'title': 'كتابة المحتوى'},
];
