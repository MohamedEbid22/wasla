import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/WithdrawBalancePageController.dart';
import 'package:waslaa/core/constant/Colors.dart';

class WithdrawBalancePage extends StatefulWidget {
  const WithdrawBalancePage({super.key});

  @override
  _WithdrawBalancePageState createState() => _WithdrawBalancePageState();
}

class _WithdrawBalancePageState extends State<WithdrawBalancePage> {
  final WithdrawBalancePageController controller =
      Get.put(WithdrawBalancePageController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryColor,
        centerTitle: true,
        title: Text(
          "سحب الرصيد",
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: ListView(
            children: [
              _buildCard(
                title: 'أدخل المبلغ',
                child: _buildAmountInput(),
              ),
              SizedBox(height: 16.h),
              _buildTotalAmount(),
              SizedBox(height: 16.h),
              _buildCard(
                title: 'اختر وسيلة السحب',
                child: _buildPaymentMethodSelection(),
              ),
              _buildDynamicFields(),
              SizedBox(height: 16.h),
              _buildFeeInfo(),
              SizedBox(height: 16.h),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required String title, required Widget child}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
      margin: EdgeInsets.symmetric(vertical: 8.h),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryColor,
              ),
            ),
            SizedBox(height: 10.h),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildAmountInput() {
    return Column(
      children: [
        TextField(
          decoration: const InputDecoration(
            labelText: 'أدخل القيمة',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.money),
          ),
          keyboardType: TextInputType.number,
          onChanged: (value) {
            controller.amount.value = value;
            controller.validateAmount();
            setState(() {});
          },
        ),
        Obx(() => Text(
              controller.amountError.value,
              style: TextStyle(color: Colors.red, fontSize: 12.sp),
            )),
      ],
    );
  }

  Widget _buildTotalAmount() {
    double total = controller.calculateTotalAmount();
    return Text(
      'المبلغ الصافي بعد الرسوم: ${total.toStringAsFixed(2)}',
      style: TextStyle(
        fontSize: 18.sp,
        fontWeight: FontWeight.bold,
        color: AppColors.primaryColor,
      ),
    );
  }

  Widget _buildPaymentMethodSelection() {
    return Column(
      children: [
        _buildPaymentOption('حساب بنكي', 'Electronic_wallet.png'),
        _buildPaymentOption('محفظة إلكترونية', 'Electronic_wallet.png'),
        _buildPaymentOption('PayPal', 'Papal.png'),
        _buildPaymentOption('InstaPay', 'InstaPay.png'),
      ],
    );
  }

  Widget _buildPaymentOption(String method, String image) {
    return GestureDetector(
      onTap: () {
        setState(() {
          controller.selectedPaymentMethod.value = method;
          controller.selectedPaymentMethodError.value = '';
        });
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Row(
          children: [
            Image.asset('assets/images/$image', width: 40.w, height: 40.h),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                method,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textcolorhome,
                ),
              ),
            ),
            Icon(
              controller.selectedPaymentMethod.value == method
                  ? Icons.check_circle
                  : Icons.circle,
              color: controller.selectedPaymentMethod.value == method
                  ? AppColors.primaryColor
                  : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicFields() {
    switch (controller.selectedPaymentMethod.value) {
      case 'حساب بنكي':
        return _buildCard(
          title: 'تفاصيل الحساب البنكي',
          child: _buildTextField('رقم الحساب البنكي', (value) {
            controller.bankAccount.value = value;
            controller.validateBankAccount();
          }, isNumeric: true),
        );
      case 'محفظة إلكترونية':
        return _buildCard(
          title: 'تفاصيل المحفظة',
          child: _buildWalletFields(),
        );
      case 'PayPal':
        return _buildCard(
          title: 'تفاصيل PayPal',
          child: _buildPaypalFields(),
        );
      case 'InstaPay':
        return _buildCard(
          title: 'تفاصيل InstaPay',
          child: _buildInstaPayFields(),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildWalletFields() {
    return Column(
      children: [
        _buildTextField('رقم المحفظة', (value) {
          controller.walletNumber.value = value;
          controller.validateWalletFields();
        }, isNumeric: true),
        Obx(() => Text(
              controller.walletNumberError.value,
              style: TextStyle(color: Colors.red, fontSize: 12.sp),
            )),
      ],
    );
  }

  Widget _buildPaypalFields() {
    return Column(
      children: [
        _buildTextField('البريد الإلكتروني', (value) {
          controller.paypalEmail.value = value;
          controller.validatePaypalFields();
        }),
        Obx(() => Text(
              controller.paypalEmailError.value,
              style: TextStyle(color: Colors.red, fontSize: 12.sp),
            )),
      ],
    );
  }

  Widget _buildInstaPayFields() {
    return Column(
      children: [
        _buildTextField('رقم حساب InstaPay', (value) {
          controller.instaPayAccount.value = value;
          controller.validateInstaPayFields();
        }, isNumeric: true),
        Obx(() => Text(
              controller.instaPayAccountError.value,
              style: TextStyle(color: Colors.red, fontSize: 12.sp),
            )),
      ],
    );
  }

  Widget _buildFeeInfo() {
    return Text(
      'سيتم خصم رسوم قدرها ${controller.feePercentage}%',
      style: TextStyle(
        fontSize: 16.sp,
        color: Colors.grey,
      ),
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: () {
        if (controller.validateInputs()) {
          Get.back();
          Get.snackbar("نجاح", "تم سحب الرصيد بنجاح");
        } else if (controller.selectedPaymentMethod.value.isEmpty) {
          Get.snackbar("خطأ", "يرجى اختيار وسيلة السحب");
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.secondaryColor,
        padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 12.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25.r),
        ),
        elevation: 5,
      ),
      child: Text(
        'سحب الرصيد',
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildTextField(String label, Function(String) onChanged,
      {bool isNumeric = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: TextField(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
        onChanged: onChanged,
      ),
    );
  }
}
