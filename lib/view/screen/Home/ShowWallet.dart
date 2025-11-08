import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/BalanceController.dart';
import 'package:waslaa/controller/Home/ShowWalletController.dart';
import 'package:waslaa/core/constant/Colors.dart';

class ShowWallet extends StatelessWidget {
  ShowWallet({super.key});

  final ShowWalletController controller = Get.put(ShowWalletController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryColor,
        centerTitle: true,
        title: Text(
          "سحب رصيد",
          style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(FontAwesomeIcons.eye, color: Colors.white, size: 22.sp),
            tooltip: "عرض المحافظ الموقوفة",
            onPressed: () {
              Get.toNamed("/UnactivePayment");
            },
          ),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'طرق السحب المسجلة',
                style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textcolorhome),
              ),
              SizedBox(height: 10.h),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return Center(
                      child: SpinKitFadingCircle(
                        color: AppColors.primaryColor,
                        size: 50.sp,
                      ),
                    );
                  }
                  if (controller.vaults.isEmpty) {
                    return Center(
                      child: Text(
                        "لا توجد محافظ متاحة",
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
                          () => _showWithdrawDialog(
                                vault["id"],
                                vault["name"],
                                double.tryParse(vault["payment_getway"]?["tax"]
                                            ?.toString() ??
                                        "0") ??
                                    0.0,
                              ),
                          vault["type"],
                          details,
                          () =>
                              _showStopConfirmationDialog(context, vault["id"]),
                          () => _onEditVault(
                              vault["id"],
                              vault["type_id"].toString(),
                              vault["name"],
                              vault["vault_no"],
                              vault["bank_account"],
                              vault["bank_name"] ?? "",
                              vault["account_username"] ?? ""));
                    },
                  );
                }),
              ),
              SizedBox(height: 20.h),
              Center(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Get.toNamed("/AddVaultPage");
                  },
                  icon: Icon(FontAwesomeIcons.plus, color: Colors.white),
                  label: Text(
                    'إضافة طريقة أخرى',
                    style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondaryColor,
                    padding:
                        EdgeInsets.symmetric(horizontal: 40.w, vertical: 14.h),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.r)),
                    elevation: 4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentCard(String name, Function()? onTap, String type,
      String details, VoidCallback onStop, VoidCallback onEdit) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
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
              Column(
                children: [
                  IconButton(
                    onPressed: onEdit,
                    icon: Icon(FontAwesomeIcons.pen,
                        color: AppColors.primaryColor, size: 24.sp),
                    tooltip: "تعديل المحفظة",
                  ),
                  IconButton(
                    onPressed: onStop,
                    icon: Icon(FontAwesomeIcons.ban,
                        color: Colors.red, size: 24.sp),
                    tooltip: "إيقاف المحفظة",
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStopConfirmationDialog(BuildContext context, int id) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.warning_amber_rounded,
                  size: 50.sp, color: Colors.redAccent),
              SizedBox(height: 10.h),
              Text("تأكيد الإيقاف",
                  style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryColor)),
            ],
          ),
          content: Text("هل أنت متأكد من أنك تريد إيقاف هذه المحفظة؟",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16.sp, color: AppColors.textcolor)),
          actionsAlignment: MainAxisAlignment.spaceAround,
          actions: [
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              label: Text("إلغاء",
                  style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textcolorhome)),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r)),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                controller.stopWallet(id);
              },
              label: Text("نعم",
                  style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.r)),
              ),
            ),
          ],
        );
      },
    );
  }
}

void _onEditVault(
  int vaultId,
  String paymentGetwayId,
  String name,
  String vaultNo,
  String bankAccount,
  String bank_name,
  String account_username,
) {
  Get.toNamed('/EditVaultPage', arguments: {
    'vaultId': vaultId,
    'paymentGetwayId': paymentGetwayId,
    'name': name,
    'vaultNo': vaultNo,
    'bankAccount': bankAccount,
    'bank_name': bank_name,
    'account_username': account_username,
  });
}

void _showWithdrawDialog(int walletId, String walletName, double tax) async {
  final ShowWalletController controller = Get.find<ShowWalletController>();
  BalanceController Balancecontroller = Get.put(BalanceController());

  final availableBalance = await controller.fetchAvailableBalance();

  if (availableBalance == null) return;

  TextEditingController amountController = TextEditingController();
  RxDouble remainingBalance = availableBalance.obs;
  RxBool isError = false.obs;

  showDialog(
    context: Get.context!,
    builder: (_) {
      return AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
        title: Text("طلب سحب",
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textcolorhome,
            ),
            textAlign: TextAlign.center),
        content: Obx(() => Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("رصيدك المتاح: ${availableBalance.toString()} جنيه",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textcolorhome,
                    )),
                SizedBox(height: 15),
                Text(
                  "سيتم خصم ${tax.toStringAsFixed(2)}% كضريبة من المبلغ المدخل",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.textcolorhome,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  onChanged: (val) {
                    double input = double.tryParse(val) ?? 0;
                    double remaining = availableBalance - input;
                    remainingBalance.value = remaining;
                    isError.value = remaining < 0;

                    double taxAmount = input * tax / 100;
                    double net = input - taxAmount;
                    controller.netAmount.value = net > 0 ? net : 0;
                  },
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
                SizedBox(height: 10.h),
                Text(
                  "المبلغ بعد الخصم: ${controller.netAmount.value.toStringAsFixed(2)} جنيه",
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  "المتبقي: ${remainingBalance.value.toStringAsFixed(2)} جنيه",
                  style: TextStyle(
                    color: isError.value ? Colors.red : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            )),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Cancel Button with style
              TextButton(
                onPressed: () => Get.back(),
                style: TextButton.styleFrom(
                  padding:
                      EdgeInsets.symmetric(vertical: 10.h, horizontal: 30.w),
                  backgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                ),
                child: Text(
                  "إلغاء",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              // Space between buttons
              SizedBox(width: 10.w),
              // Withdraw Button
              ElevatedButton(
                onPressed: () async {
                  double enteredAmount =
                      double.tryParse(amountController.text) ?? 0;
                  if (enteredAmount <= 0 || isError.value) {
                    Get.snackbar(
                        "تنبيه", "أدخل مبلغ صحيح أقل من الرصيد المتاح");
                    return;
                  }
                  Get.back();
                  await controller.sendWithdrawRequest(
                      walletId, enteredAmount, tax);
                  await Balancecontroller.fetchBalance();
                  await Balancecontroller.fetchTransactions();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondaryColor,
                  padding:
                      EdgeInsets.symmetric(vertical: 10.h, horizontal: 30.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                ),
                child: Text(
                  'سحب',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}
