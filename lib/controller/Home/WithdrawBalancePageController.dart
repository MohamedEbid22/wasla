import 'package:get/get.dart';

class WithdrawBalancePageController extends GetxController {
  RxString amount = ''.obs;
  RxString amountError = ''.obs;

  RxString selectedPaymentMethod = ''.obs;
  RxString selectedPaymentMethodError = ''.obs;

  RxString bankAccount = ''.obs;
  RxString bankAccountError = ''.obs;

  RxString walletNumber = ''.obs;
  RxString walletNumberError = ''.obs;

  RxString paypalEmail = ''.obs;
  RxString paypalEmailError = ''.obs;

  RxString instaPayAccount = ''.obs;
  RxString instaPayAccountError = ''.obs;

  double feePercentage = 2.0;

  double calculateTotalAmount() {
    if (amount.value.isEmpty) return 0.0;
    try {
      double value = double.parse(amount.value);
      double fee = value * feePercentage / 100;
      return value - fee;
    } catch (e) {
      return 0.0;
    }
  }

  bool validateInputs() {
    bool isValid = true;

    if (amount.value.isEmpty) {
      amountError.value = 'الرجاء إدخال مبلغ السحب';
      isValid = false;
    } else {
      amountError.value = '';
    }

    if (selectedPaymentMethod.value.isEmpty) {
      selectedPaymentMethodError.value = 'يرجى اختيار وسيلة السحب';
      isValid = false;
    } else {
      selectedPaymentMethodError.value = '';
    }

    switch (selectedPaymentMethod.value) {
      case 'حساب بنكي':
        if (bankAccount.value.isEmpty) {
          bankAccountError.value = 'يرجى إدخال رقم الحساب البنكي';
          isValid = false;
        } else {
          bankAccountError.value = '';
        }
        break;
      case 'محفظة إلكترونية':
        if (walletNumber.value.isEmpty) {
          walletNumberError.value = 'يرجى إدخال رقم المحفظة';
          isValid = false;
        } else {
          walletNumberError.value = '';
        }
        break;
      case 'PayPal':
        if (paypalEmail.value.isEmpty) {
          paypalEmailError.value = 'يرجى إدخال البريد الإلكتروني';
          isValid = false;
        } else {
          paypalEmailError.value = '';
        }
        break;
      case 'InstaPay':
        if (instaPayAccount.value.isEmpty) {
          instaPayAccountError.value = 'يرجى إدخال رقم الحساب';
          isValid = false;
        } else {
          instaPayAccountError.value = '';
        }
        break;
    }

    return isValid;
  }

  void validateAmount() {
    if (amount.value.isEmpty) {
      amountError.value = 'الرجاء إدخال مبلغ السحب';
    } else {
      amountError.value = '';
    }
  }

  void validateBankAccount() {
    if (bankAccount.value.isEmpty) {
      bankAccountError.value = 'يرجى إدخال رقم الحساب البنكي';
    } else {
      bankAccountError.value = '';
    }
  }

  void validateWalletFields() {
    if (walletNumber.value.isEmpty) {
      walletNumberError.value = 'يرجى إدخال رقم المحفظة';
    } else {
      walletNumberError.value = '';
    }
  }

  void validatePaypalFields() {
    if (paypalEmail.value.isEmpty) {
      paypalEmailError.value = 'يرجى إدخال البريد الإلكتروني';
    } else {
      paypalEmailError.value = '';
    }
  }

  void validateInstaPayFields() {
    if (instaPayAccount.value.isEmpty) {
      instaPayAccountError.value = 'يرجى إدخال رقم الحساب';
    } else {
      instaPayAccountError.value = '';
    }
  }
}
