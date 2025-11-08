import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:waslaa/SplashScreen.dart';
import 'package:waslaa/controller/Home/PaymentWebView.dart';
import 'package:waslaa/core/function/onbordingStat.dart';
import 'package:waslaa/view/screen/Auth/ChangePass.dart';
import 'package:waslaa/view/screen/Auth/ForgetPassword.dart';
import 'package:waslaa/view/screen/Auth/Login.dart';
import 'package:waslaa/view/screen/Auth/SignUp.dart';
import 'package:waslaa/view/screen/Auth/VerifiEmailPass.dart';
import 'package:waslaa/view/screen/Auth/VerificationEmail.dart';
import 'package:waslaa/view/screen/Home/EditDealPage.dart';
import 'package:waslaa/view/screen/Home/EditWallet.dart';
import 'package:waslaa/view/screen/Home/ManualRechargePage.dart';
import 'package:waslaa/view/screen/Home/MessagePage.dart';
import 'package:waslaa/view/screen/Home/MyOffersPage.dart';
import 'package:waslaa/view/screen/Home/ShowWallet.dart';
import 'package:waslaa/view/screen/Home/AddDealPage.dart';
import 'package:waslaa/view/screen/Home/BalancePage.dart';
import 'package:waslaa/view/screen/Home/EditProfilePage.dart';
import 'package:waslaa/view/screen/Home/EditProjectPage.dart';
import 'package:waslaa/view/screen/Home/FreelancerListPage.dart';
import 'package:waslaa/view/screen/Home/HomeScreen.dart';
import 'package:waslaa/view/screen/Home/MyDealDetailsPage.dart';
import 'package:waslaa/view/screen/Home/MyDealsPage.dart';
import 'package:waslaa/view/screen/Home/NotificationsPage.dart';
import 'package:waslaa/view/screen/Home/ProfileOWNPage.dart';
import 'package:waslaa/view/screen/Home/AllDelasDetailsPage.dart';
import 'package:waslaa/view/screen/Home/UserProfilePage.dart';
import 'package:waslaa/view/screen/Home/ServicesListPage.dart';
import 'package:waslaa/view/screen/Home/UnactivePayment.dart';
import 'package:waslaa/view/screen/Home/UploadProjectPage.dart';
import 'package:waslaa/view/screen/Onbording/OnbordingPage.dart';
import 'package:waslaa/view/widget/Home/AddWallet.dart';
import 'package:waslaa/view/widget/Home/VerificationPage.dart';

List<GetPage<dynamic>>? routes = [
  GetPage(
    name: "/",
    page: () => OnboardingPage(
      pages: Onbordingstat(),
    ),
  ),
  GetPage(
    name: "/SplashScreen",
    page: () => SplashScreen(), // ربط SplashScreen
  ),
  GetPage(name: "/LoginScreen", page: () => LoginScreen()),
  GetPage(name: "/Signup", page: () => Signup()),
  GetPage(
    name: "/Verificationemail",
    page: () => VerificationEmail(),
  ),
  GetPage(name: "/Forgetpassword", page: () => Forgetpassword()),
  GetPage(name: "/Changepasswoed", page: () => Changepasswoed()),
  GetPage(name: "/HomeScreen", page: () => HomeScreen()),
  GetPage(
    name: "/AllDelasDetailsPage",
    page: () => AllDelasDetailsPage(),
  ),
  GetPage(
    name: '/FreelancerListPage',
    page: () => FreelancerListPage(),
  ),
  GetPage(name: "/ProfileGusetPage", page: () => ProfileGuestPage()),
  GetPage(name: "/NotificationsPage", page: () => NotificationsPage()),
  GetPage(name: "/AddDealPage", page: () => AddDealPage()),
  GetPage(name: "/EditProfilePage", page: () => EditProfilePage()),
  GetPage(name: "/BalancePage", page: () => BalancePage()),
  GetPage(name: "/AddBalancePage", page: () => ShowWallet()),
  GetPage(name: "/MyDealPage", page: () => MyDealPage()),
  GetPage(
    name: "/MyProjectDetails",
    page: () => MyDealDetails(projectData: Get.arguments),
  ),
  GetPage(
    name: "/VerifiEmailPass",
    page: () => VerifiEmailPass(),
  ),
  GetPage(name: "/UploadProjectPage", page: () => UploadProjectPage()),
  GetPage(name: '/EditProjectPage', page: () => EditProjectPage()),
  GetPage(name: "/ServicesListPage", page: () => ServicesListPage()),
  GetPage(name: '/UnactivePayment', page: () => UnactivePayment()),
  GetPage(name: "/AddVaultPage", page: () => AddVaultPage()),
  GetPage(
    name: "/EditVaultPage",
    page: () {
      final arguments = Get.arguments; // Retrieve the arguments
      return EditVaultPage(
        vaultId: arguments['vaultId'],
        paymentGetwayId: arguments['paymentGetwayId'],
        name: arguments['name'],
        vaultNo: arguments['vaultNo'],
        bankAccount: arguments['bankAccount'],
        bank_name: arguments['bank_name'],
        account_username: arguments['account_username'],
        instapay: arguments['vaultNo'],
      );
    },
  ),
  GetPage(name: '/payment', page: () => PaymentWebView(iframeUrl: "")),
  GetPage(
      name: '/MyDealDetails',
      page: () => MyDealDetails(
            projectData: {},
          )),
  GetPage(
      name: "/EditDealPage",
      page: () => EditDealPage(
            projectData: {},
          )),
  GetPage(name: "/UserProfilePage", page: () => UserProfilePage()),
  GetPage(name: "/VerificationPage", page: () => VerificationPage()),
  GetPage(
    name: '/ChatScreen',
    page: () {
      final args = Get.arguments; // استرجاع المعطيات من Get.arguments
      return ChatScreen(
        userId: args['userId'], // معرف المستخدم
        freelancerName: args['freelancerName'], // اسم مقدم العرض
        chatId: args['chatId'], // معرف المحادثة
        recipientId: args['recipientId'], // معرف المستلم
        dealId: args['dealId'], // معرف الصفقة
        freelancerimage: args['freelancerImage'],
        chat_stuta: args['status']?.toString() ?? "open",
      );
    },
  ),
  GetPage(name: "/ShowWallet", page: () => ShowWallet()),
  GetPage(name: "/ManualRecharge", page: () => ManualRechargePage()),
  GetPage(name: "/MyOffersPage", page: () => MyOffersPage()),
];
