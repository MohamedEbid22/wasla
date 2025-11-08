import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:waslaa/controller/Home/BalanceController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/widget/Home/_buildTransactionItem.dart';

class BalancePage extends StatelessWidget {
  BalancePage({super.key});
  BalanceController controller = Get.put(BalanceController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF0F2F5), // لون خلفية ناعم
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryColor,
        centerTitle: true,
        title: Text(
          "رصيدي",
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await controller.fetchBalance();
          await controller.fetchTransactions();
        },
        color: AppColors.primaryColor,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Stack(
            children: [
              // المحتوى القابل للسكرول
              SingleChildScrollView(
                padding:
                    EdgeInsets.only(bottom: 100.h), // علشان ما يغطيش الأزرار
                child: Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // بطاقة الرصيد الكلي
                      Container(
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.secondaryColor,
                              AppColors.secondaryColor,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Obx(() => _buildBalanceCard(
                              'الرصيد الكلي',
                              '${controller.totalBalance.value} \$',
                              FontAwesomeIcons.wallet,
                              20.sp,
                            )),
                      ),
                      SizedBox(height: 15.h),

                      // الرصيد المعلق والمتاح
                      Obx(() => Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: EdgeInsets.all(15.w),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.secondaryColor,
                                        AppColors.primaryColor,
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(15.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 10,
                                        offset: Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: _buildBalanceCard(
                                    'الرصيد المعلق',
                                    '${controller.pendingBalance.value} \$',
                                    FontAwesomeIcons.hourglassHalf,
                                    13.5.sp,
                                  ),
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Container(
                                  padding: EdgeInsets.all(15.w),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.primaryColor,
                                        AppColors.secondaryColor,
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(15.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 10,
                                        offset: Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: _buildBalanceCard(
                                    'الرصيد المتاح',
                                    '${controller.availableBalance.value} \$',
                                    FontAwesomeIcons.moneyBillWave,
                                    13.5.sp,
                                  ),
                                ),
                              ),
                            ],
                          )),
                      SizedBox(height: 25.h),

                      // عنوان المعاملات المالية
                      Text(
                        'المعاملات المالية',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 10.h),

                      // قائمة المعاملات
                      Obx(() {
                        if (controller.isLoading)
                          return Center(child: CircularProgressIndicator());
                        else if (controller.transactions.isEmpty)
                          return Center(
                            child: Text(
                              'لا توجد معاملة مالية متاحة',
                              style:
                                  TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                          );
                        else
                          return Column(
                              children:
                                  controller.transactions.map((transaction) {
                            String title = transaction['type'] == 'recharge'
                                ? 'إيداع'
                                : 'سحب';
                            String amount =
                                transaction['amount']?.toString() ?? '0';
                            String realAmount =
                                transaction['real_amount']?.toString() ?? '0';
                            String date =
                                transaction['date']?.split(' ')[0] ?? '';
                            String time =
                                transaction['date']?.split(' ')[1] ?? '';
                            String status =
                                (transaction['status'] == 'approved' ||
                                        transaction['status'] == '1')
                                    ? 'تم'
                                    : 'معلق';
                            IconData icon = transaction['type'] == 'recharge'
                                ? FontAwesomeIcons.plusCircle
                                : FontAwesomeIcons.minusCircle;
                            Color color = transaction['type'] == 'recharge'
                                ? Colors.green
                                : Colors.red;
                            String way = transaction['way'] ?? '';
                            String file = transaction['file'] ?? '';

                            return TransactionItem(
                              title: title,
                              amount: '$amount \$',
                              realAmount: '$realAmount \$',
                              date: date,
                              time: time,
                              status: status,
                              icon: icon,
                              color: color,
                              way: way,
                              file: file,
                            );
                          }).toList());
                        SizedBox(height: 20.h);
                      })
                    ],
                  ),
                ),
              ),

              // الأزرار الثابتة في الأسفل
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 20.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          _showRechargeMethodDialog(context);
                        },
                        icon: Icon(FontAwesomeIcons.creditCard,
                            color: Colors.white),
                        label: Text(
                          'شحن',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondaryColor,
                          padding: EdgeInsets.symmetric(
                              horizontal: 25.w, vertical: 14.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30.r),
                          ),
                          elevation: 4,
                        ),
                      ),
                      SizedBox(width: 15.w),
                      ElevatedButton.icon(
                        onPressed: () {
                          Get.toNamed("/ShowWallet");
                        },
                        icon: Icon(FontAwesomeIcons.moneyBillAlt,
                            color: Colors.white),
                        label: Text(
                          'سحب',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          padding: EdgeInsets.symmetric(
                              horizontal: 25.w, vertical: 14.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30.r),
                          ),
                          elevation: 4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard(
      String title, String balance, IconData icon, double size) {
    return Container(
      height: 60.h,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 19.sp, color: Colors.white),
              SizedBox(width: 8.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: size,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Text(
            balance,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _showRechargeMethodDialog(BuildContext context) {
    Get.defaultDialog(
      title: ' ',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'اختر نوع الشحن',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textcolorhome,
            ),
          ),
          SizedBox(height: 25.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () {
                  Get.back(); // إغلاق نافذة الاختيار
                  _showAddBalanceDialog(context); // فتح نافذة الشحن الإلكتروني
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                ),
                child: Text(
                  'إلكتروني',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Get.back(); // أغلق النافذة
                  Get.toNamed("/ManualRecharge"); // اذهب لصفحة الشحن اليدوي
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondaryColor,
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                ),
                child: Text(
                  '  يدوي  ',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddBalanceDialog(BuildContext context) {
    Get.defaultDialog(
      title: '  ',
      content: GetBuilder<BalanceController>(
        init: BalanceController(),
        builder: (controller) {
          return Padding(
            padding: EdgeInsets.all(5.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'الشحن الالكتروني',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textcolorhome,
                  ),
                ),
                SizedBox(height: 10.h),
                // طرق الدفع
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildPaymentMethod(
                        'Paymob', 'assets/images/paymobLogo.png', controller),
                  ],
                ),
                SizedBox(height: 20.h),
                // إدخال المبلغ
                TextField(
                  controller: controller.amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    prefixIcon: Icon(FontAwesomeIcons.dollarSign,
                        color: AppColors.primaryColor),
                    labelText: 'أدخل المبلغ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15.r),
                      borderSide: BorderSide(color: AppColors.primaryColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15.r),
                      borderSide: BorderSide(color: AppColors.secondaryColor),
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                // زر الدفع
                ElevatedButton(
                  onPressed:
                      controller.isLoading ? null : controller.addBalance,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                    padding:
                        EdgeInsets.symmetric(vertical: 10.h, horizontal: 100.w),
                  ),
                  child: controller.isLoading
                      ? SizedBox(
                          height: 24.h,
                          width: 24.h,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'شحن',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPaymentMethod(
      String method, String asset, BalanceController controller) {
    return GestureDetector(
      onTap: () {
        controller.selectedPaymentMethod = method; // تأكد من استخدام .value
        controller.update();
      },
      child: Card(
        elevation: controller.selectedPaymentMethod == method ? 4 : 1,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
        child: Container(
          decoration: BoxDecoration(
            border: controller.selectedPaymentMethod == method
                ? Border.all(color: AppColors.secondaryColor, width: 2)
                : null,
            borderRadius: BorderRadius.circular(10.r),
          ),
          padding: EdgeInsets.all(8.w),
          child: Image.asset(asset, width: 200.w, height: 50.h),
        ),
      ),
    );
  }
}
