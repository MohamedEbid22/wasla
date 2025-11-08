// add_vault_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/AddWalletController.dart';
import 'package:waslaa/core/constant/Colors.dart';

class AddVaultPage extends StatelessWidget {
  final AddWalletController controller = Get.put(AddWalletController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryColor,
        centerTitle: true,
        title: Text(
          "إضافة محفظة",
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
          child: Obx(() {
            if (controller.isLoading.value) {
              return Center(
                child: SpinKitFadingCircle(
                  color: AppColors.primaryColor,
                  size: 50.sp,
                ),
              );
            }

            return ListView(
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
            );
          }),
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

  Widget _buildPaymentTypeSelection() {
    return Column(
      children: controller.paymentTypes.map((type) {
        return RadioListTile<String>(
          title: Text(
            type["name"],
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textcolorhome,
            ),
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
      onChanged: (value) => controller.name.value = value,
      decoration: InputDecoration(
        labelText: 'اسم المحفظة',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.wallet, color: AppColors.secondaryColor),
      ),
    );
  }

  Widget _buildInstapayInput() {
    return TextField(
      onChanged: (value) => controller.instapayNo.value = value,
      decoration: InputDecoration(
        labelText: 'رقم انستاباي',
        border: OutlineInputBorder(),
        prefixIcon:
            Icon(Icons.alternate_email, color: AppColors.secondaryColor),
      ),
      keyboardType: TextInputType.text,
    );
  }

  Widget _buildVaultNoInput() {
    return TextField(
      onChanged: (value) => controller.vaultNo.value = value,
      decoration: InputDecoration(
        labelText: 'رقم المحفظة',
        border: OutlineInputBorder(),
        prefixIcon:
            Icon(Icons.confirmation_number, color: AppColors.secondaryColor),
      ),
      keyboardType: TextInputType.number,
    );
  }

  Widget _buildBankNameInput() {
    return TextField(
      onChanged: (value) => controller.bankName.value = value,
      decoration: InputDecoration(
        labelText: 'اسم البنك',
        border: OutlineInputBorder(),
        prefixIcon:
            Icon(Icons.account_balance, color: AppColors.secondaryColor),
      ),
      keyboardType: TextInputType.name,
    );
  }

  Widget _buildBankAccountInput() {
    return TextField(
      onChanged: (value) => controller.bankAccount.value = value,
      decoration: InputDecoration(
        labelText: 'رقم الحساب البنكي',
        border: OutlineInputBorder(),
        prefixIcon:
            Icon(Icons.account_balance, color: AppColors.secondaryColor),
      ),
      keyboardType: TextInputType.number,
    );
  }

  Widget _buildAccountHolderInput() {
    return TextField(
      onChanged: (value) => controller.accountHolderName.value = value,
      decoration: InputDecoration(
        labelText: 'اسم صاحب الحساب',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.person, color: AppColors.secondaryColor),
      ),
      keyboardType: TextInputType.name,
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: () {
        controller.addVault();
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
        'إضافة',
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
