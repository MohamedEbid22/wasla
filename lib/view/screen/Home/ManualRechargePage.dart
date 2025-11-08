import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:waslaa/controller/Home/ManualRechargeController.dart';
import 'package:waslaa/core/constant/Colors.dart';

class ManualRechargePage extends StatelessWidget {
  ManualRechargePage({Key? key}) : super(key: key);

  final controller = Get.put(ManualRechargeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("الشحن اليدوي",
            style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
        centerTitle: true,
        backgroundColor: AppColors.primaryColor,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Instructions
                Card(
                  color: Colors.yellow[100],
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r)),
                  elevation: 2,
                  child: Padding(
                    padding: EdgeInsets.all(15.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("🔰 خطوات الشحن اليدوي:",
                            style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.black)),
                        SizedBox(height: 8.h),
                        Text("1. اختر طريقة التحويل (مثلاً: فودافون كاش)."),
                        Text("2. قم بالتحويل إلى الرقم الموضح."),
                        Text("3. أدخل المبلغ الذي قمت بتحويله."),
                        Text("4. سيتم خصم عمولة حسب طريقة التحويل."),
                        Text("5. ارفع صورة الإيصال."),
                        Text("6. يمكنك إضافة ملاحظة إن أردت."),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                // Toggle Payment Methods
                Obx(() => Center(
                      child: ElevatedButton(
                        onPressed: () {
                          controller.showPaymentMethods.value =
                              !controller.showPaymentMethods.value;
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              controller.showPaymentMethods.value
                                  ? "إخفاء طرق التحويل"
                                  : "عرض طرق التحويل المتاحة",
                              style: TextStyle(
                                  fontSize: 16.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                            SizedBox(
                              width: 5.w,
                            ),
                            Icon(Icons.keyboard_arrow_down_rounded,
                                color: Colors.white),
                          ],
                        ),
                      ),
                    )),

                // Payment Methods
                Obx(() => controller.showPaymentMethods.value
                    ? buildPaymentMethods()
                    : SizedBox.shrink()),

                SizedBox(height: 20.h),
                Divider(),

                // Amount Field
                TextField(
                  controller: controller.amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "المبلغ",
                    prefixIcon: Icon(FontAwesomeIcons.dollarSign),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.r)),
                  ),
                ),

                SizedBox(height: 15.h),
                Obx(() => Center(
                      child: Text(
                        "المبلغ بعد الخصم: ${controller.finalAmount.value.toStringAsFixed(2)} جنيه",
                        style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.green[700]),
                      ),
                    )),
                SizedBox(height: 15.h),

                // Final Amount with deduction

                // Method Field
                Obx(() => DropdownButtonFormField<String>(
                      value: controller.methodController.text.isEmpty
                          ? null
                          : controller.methodController.text,
                      items: controller.paymentMethods
                          .map<DropdownMenuItem<String>>((method) {
                        return DropdownMenuItem<String>(
                          value: method['name'],
                          child: Text(method['name']),
                        );
                      }).toList(),
                      onChanged: (value) {
                        controller.methodController.text = value!;
                        controller.updateFinalAmount();
                      },
                      decoration: InputDecoration(
                        labelText: "طريقة التحويل",
                        prefixIcon: Icon(FontAwesomeIcons.moneyCheckAlt),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.r)),
                      ),
                    )),

                SizedBox(height: 20.h),

                // Notes Field
                TextField(
                  controller: controller.noteController,
                  decoration: InputDecoration(
                    labelText: "ملاحظات (اختياري)",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.r)),
                  ),
                  maxLines: 2,
                ),

                SizedBox(height: 20.h),

                // Receipt Upload
                Obx(() => GestureDetector(
                      onTap: controller.pickImage,
                      child: Container(
                        height: 150.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: controller.receiptImage.value == null
                            ? Center(
                                child: Text(
                                  "اضغط لاختيار صورة الإيصال",
                                  style: TextStyle(fontSize: 15.sp),
                                ),
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(10.r),
                                child: Image.file(
                                    controller.receiptImage.value!,
                                    fit: BoxFit.cover),
                              ),
                      ),
                    )),

                SizedBox(height: 30.h),

                // Submit Button
                Center(
                  child: Obx(() => ElevatedButton(
                        onPressed: controller.isLoading.value
                            ? null
                            : controller.submitRechargeRequest,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondaryColor,
                          padding: EdgeInsets.symmetric(
                              horizontal: 40.w, vertical: 15.h),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25.r)),
                        ),
                        child: controller.isLoading.value
                            ? SizedBox(
                                width: 24.w,
                                height: 24.w,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                "إرسال الطلب",
                                style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
                              ),
                      )),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildPaymentMethods() {
    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 15.h),
            Text("💳 طرق التحويل المتاحة:",
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
            SizedBox(height: 10.h),
            ...controller.paymentMethods.map((method) {
              return Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r)),
                child: ListTile(
                  onTap: () {
                    controller.methodController.text = method['name'];
                    controller.updateFinalAmount();
                    controller.showPaymentMethods.value = false;
                  },
                  leading: Icon(FontAwesomeIcons.moneyCheckAlt,
                      color: AppColors.primaryColor),
                  title: Text(method['name'],
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      "📞 الرقم: ${method['number'] ?? "غير متوفر"}\n٪ الخصم: ${method['tax']}"),
                ),
              );
            }).toList(),
            SizedBox(height: 20.h),
          ],
        ));
  }
}
