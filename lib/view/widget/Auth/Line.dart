import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Line extends StatelessWidget {
  const Line({super.key});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          const TextSpan(
            text: "_______________",
            style: TextStyle(
              color: Color.fromARGB(255, 202, 202, 202),
            ),
          ),
          TextSpan(
            text: "  او  ",
            style: TextStyle(
              color: Colors.black,
              fontFamily: 'Tajawal',
              fontSize: 15.sp,
            ),
          ),
          const TextSpan(
            text: "_______________",
            style: TextStyle(
              color: Color.fromARGB(255, 202, 202, 202),
            ),
          ),
        ],
      ),
    );
  }
}
