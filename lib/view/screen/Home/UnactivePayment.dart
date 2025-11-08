import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/UnactivePaymentController.dart';
import 'package:waslaa/core/constant/Colors.dart';

class UnactivePayment extends StatelessWidget {
  UnactivePayment({super.key});

  final UnactivePaymentController controller =
      Get.put(UnactivePaymentController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryColor,
        centerTitle: true,
        title: Text(
          "المحافظ الموقوفة",
          style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SpinKitFadingCircle(
                              color: AppColors.primaryColor, size: 50.sp),
                          SizedBox(height: 20.h),
                        ],
                      ),
                    );
                  }
                  if (controller.vaults.isEmpty) {
                    return Center(
                      child: Text(
                        "لا توجد محافظ موقوفة",
                        style: TextStyle(
                            fontSize: 16.sp, fontWeight: FontWeight.bold),
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: controller.vaults.length,
                    itemBuilder: (context, index) {
                      final vault = controller.vaults[index];
                      String details = vault["vault_no"].isNotEmpty
                          ? vault["vault_no"]
                          : vault["bank_account"];
                      return _buildPaymentCard(
                        vault["name"],
                        vault["type"],
                        details,
                        () =>
                            _showReturnConfirmationDialog(context, vault["id"]),
                      );
                    },
                  );
                }),
              ),
              SizedBox(height: 5.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentCard(
      String name, String type, String details, VoidCallback onReturn) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
      elevation: 4,
      margin: EdgeInsets.only(bottom: 15.h),
      child: Padding(
        padding: EdgeInsets.all(15.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(FontAwesomeIcons.wallet,
                    color: AppColors.primaryColor, size: 30.sp),
                SizedBox(width: 15.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textcolorhome)),
                    SizedBox(height: 5.h),
                    Text(type,
                        style: TextStyle(
                            fontSize: 16.sp, color: Colors.grey[700])),
                    SizedBox(height: 5.h),
                    Text(details,
                        style: TextStyle(
                            fontSize: 14.sp, color: Colors.grey[600])),
                  ],
                ),
              ],
            ),
            IconButton(
              onPressed: onReturn,
              icon:
                  Icon(FontAwesomeIcons.undo, color: Colors.green, size: 24.sp),
              tooltip: "إعادة تفعيل المحفظة",
            ),
          ],
        ),
      ),
    );
  }

  void _showReturnConfirmationDialog(BuildContext context, int id) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
          title: Text("تأكيد الإعادة",
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryColor)),
          content: Text("هل أنت متأكد من أنك تريد إعادة تفعيل هذه المحفظة؟",
              textAlign: TextAlign.center, style: TextStyle(fontSize: 16.sp)),
          actionsAlignment: MainAxisAlignment.spaceAround,
          actions: [
            ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text("إلغاء",
                    style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textcolorhome))),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                controller.returnWallet(id);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: Text("نعم",
                  style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
