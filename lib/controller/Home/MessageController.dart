import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MessageController extends GetxController {
  var token = ''.obs;
  var userName = ''.obs;
  var userEmail = ''.obs;
  var userType = ''.obs; // استخدم string بدلاً من int
  var typeuser = 0.obs; // نوع المستخدم

  Future<void> getUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token.value = prefs.getString('token') ?? '';
    userName.value = prefs.getString('userName') ?? '';
    userEmail.value = prefs.getString('userEmail') ?? '';
    userType.value = prefs.getString('usertype') ?? '';

    // تحديد قيمة typeuser بناءً على userType
    if (userType.value == 'FREALANCER_USER' ||
        userType.value == 'CRAFTSMAN_USER') {
      typeuser.value = 2;
    } else if (userType.value == 'CLIENT_USER') {
      typeuser.value = 1;
    } else {
      typeuser.value = 0;
    }
  }

  @override
  void onInit() {
    super.onInit();
    getUserData();
  }
}
