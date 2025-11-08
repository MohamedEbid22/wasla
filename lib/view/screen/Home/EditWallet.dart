import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/EditWalletController.dart';
import 'package:waslaa/core/constant/Colors.dart';

class EditVaultPage extends StatelessWidget {
  final EditWalletController controller = Get.put(EditWalletController());

  EditVaultPage({
    Key? key,
    required this.vaultId,
    required this.paymentGetwayId,
    required this.name,
    required this.vaultNo,
    required this.bankAccount,
    required this.bank_name,
    required this.account_username,
    required this.instapay,
  }) : super(key: key) {
    // Initialize controller values
    controller.selectedPaymentType.value = paymentGetwayId;
    controller.nameController.text = name;
    controller.vaultNoController.text = vaultNo;
    controller.bankAccountController.text = bankAccount;
    controller.bankNameController.text = bank_name;
    controller.UserbankAccountController.text = account_username;
    controller.instpayController.text = instapay;
  }

  final int vaultId;
  final String paymentGetwayId;
  final String name;
  final String vaultNo;
  final String bankAccount;
  final String bank_name;
  final String account_username;
  final String instapay;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        centerTitle: true,
        title: Text(
          "تعديل المحفظة",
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
        child: Obx(() {
          // Check loading state
          if (controller.isLoading.value) {
            return Center(
              child: SpinKitFadingCircle(
                color: AppColors.primaryColor,
                size: 50.sp,
              ),
            );
          }

          return Padding(
            padding: EdgeInsets.all(16.w),
            child: ListView(
              children: [
                _buildCard(
                  title: 'اختر نوع المحفظة',
                  child: _buildPaymentTypeSelection(),
                ),
                _buildCard(
                  title: 'أدخل اسم المحفظة',
                  child: _buildNameInput(),
                ),

                // انستاباي (paymentType = '1')
                if (controller.selectedPaymentType.value == '1') ...[
                  _buildCard(
                    title: 'رقم انستاباي',
                    child: _buildInstapayInput(),
                  ),
                ],

                // رقم المحفظة (paymentType = '2')
                if (controller.selectedPaymentType.value == '2') ...[
                  _buildCard(
                    title: 'رقم المحفظة',
                    child: _buildVaultNoInput(),
                  ),
                ],

                // الحساب البنكي (paymentType = '3')
                if (controller.selectedPaymentType.value == '3') ...[
                  _buildCard(
                    title: 'اسم البنك',
                    child: _buildBankNameInput(),
                  ),
                  _buildCard(
                    title: 'اسم صاحب الحساب',
                    child: _buildAccountHolderInput(),
                  ),
                  _buildCard(
                    title: 'رقم الحساب البنكي',
                    child: _buildBankAccountInput(),
                  ),
                ],
                SizedBox(height: 20.h),
                _buildSubmitButton(),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCard({required String title, required Widget child}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
      elevation: 4,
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

  Widget _buildPaymentTypeSelection() {
    return Column(
      children: controller.paymentTypes.map((type) {
        return RadioListTile<String>(
          title: Text(
            type["name"],
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
          ),
          value: type["id"].toString(),
          groupValue: controller.selectedPaymentType.value,
          onChanged: (value) {
            controller.selectedPaymentType.value = value!;
          },
          activeColor: AppColors.secondaryColor,
        );
      }).toList(),
    );
  }

  Widget _buildNameInput() {
    return TextField(
      controller: controller.nameController,
      decoration: InputDecoration(
        labelText: 'اسم المحفظة',
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _buildVaultNoInput() {
    return TextField(
      controller: controller.vaultNoController,
      decoration: InputDecoration(
        labelText: 'رقم المحفظة',
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
    );
  }

  Widget _buildBankAccountInput() {
    return TextField(
      controller: controller.bankAccountController,
      decoration: InputDecoration(
        labelText: 'رقم الحساب البنكي',
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: () {
        controller.editVault(vaultId);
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
        'حفظ التعديلات',
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildBankNameInput() {
    return TextField(
      controller: controller.bankNameController,
      decoration: InputDecoration(
        labelText: 'اسم البنك',
        border: OutlineInputBorder(),
        prefixIcon:
            Icon(Icons.account_balance, color: AppColors.secondaryColor),
      ),
      keyboardType: TextInputType.name,
    );
  }

  Widget _buildAccountHolderInput() {
    return TextField(
      controller: controller.UserbankAccountController,
      decoration: InputDecoration(
        labelText: 'اسم صاحب الحساب',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.person, color: AppColors.secondaryColor),
      ),
      keyboardType: TextInputType.name,
    );
  }

  Widget _buildInstapayInput() {
    return TextField(
      controller: controller.instpayController,
      decoration: InputDecoration(
        labelText: 'رقم انستاباي',
        border: OutlineInputBorder(),
        prefixIcon:
            Icon(Icons.alternate_email, color: AppColors.secondaryColor),
      ),
      keyboardType: TextInputType.text,
    );
  }
}
