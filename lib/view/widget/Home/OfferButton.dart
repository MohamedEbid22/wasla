import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:waslaa/core/constant/Colors.dart';

class OfferButton extends StatelessWidget {
  const OfferButton({Key? key, required this.onPressed, required this.Offer})
      : super(key: key);

  final Function()? onPressed;
  final bool Offer;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onPressed,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'العروض المقدمة',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textcolorhome,
              ),
            ),
            // Conditional rendering for the icon
            Icon(
              Offer
                  ? Icons.arrow_drop_up_outlined
                  : Icons.arrow_drop_down_outlined,
              size: 30.sp,
              color: const Color.fromARGB(255, 74, 74, 74),
            ),
          ],
        ),
      ),
    );
  }
}
