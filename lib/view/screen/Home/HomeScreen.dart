import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_links/app_links.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:waslaa/controller/Home/HomeController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/view/screen/Home/AddDealPage.dart';
import 'package:waslaa/view/screen/Home/HomePage.dart';
import 'package:waslaa/view/screen/Home/MessagePage.dart';
import 'package:waslaa/view/screen/Home/MyOffersPage.dart';
import 'package:waslaa/view/screen/Home/ProfileOWNPage.dart';
import 'package:waslaa/view/screen/Home/AllDealsPage.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;

  const HomeScreen({super.key, this.initialIndex = 4});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 4; // Default screen
  int type = 0; // User type (0 = Guest, 1 = Logged In)
  late AppLinks _appLinks; // For handling links
  final HomeController controller = Get.put(HomeController());

  @override
  void initState() {
    super.initState();
    index = widget.initialIndex;
    _setupAppLinks(); // Setup deep links
  }

  Future<void> _setupAppLinks() async {
    _appLinks = AppLinks();

    // Handle the initial deep link (when app is first opened)
    final Uri? initialLink = await _appLinks.getInitialLink();
    _handleIncomingLink(initialLink);

    // Listen for deep links while the app is running
    _appLinks.uriLinkStream.listen((Uri? uri) {
      _handleIncomingLink(uri); // Handle any new link
    }, onError: (err) {
      print('Error receiving link: $err');
    });
  }

  void _handleIncomingLink(Uri? uri) {
    if (uri != null) {
      // Handle the deep link and navigate to the appropriate page
      switch (uri.path) {
        case '/home':
          setState(() {
            index = 4; // Go to Home Page
          });
          break;
        case '/projects':
          setState(() {
            index = 1; // Go to Projects Page
          });
          break;
        case '/add':
          setState(() {
            index = 2; // Go to Add Project Page
          });
          break;
        case '/profile':
          setState(() {
            index = 0; // Go to Profile Page
          });
          break;
        default:
          // Handle other deep link cases if needed
          print('Unhandled deep link: ${uri.path}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      Icon(Icons.home_rounded,
          size: 27.sp,
          color: index == 4 ? AppColors.secondaryColor : Colors.white),
      Icon(Icons.work_rounded,
          size: 27.sp,
          color: index == 3 ? AppColors.secondaryColor : Colors.white),
      controller.typeuser == 2
          ? Icon(Icons.list_alt,
              size: 27.sp,
              color: index == 2 ? AppColors.secondaryColor : Colors.white)
          : Icon(Icons.add_rounded,
              size: 27.sp,
              color: index == 2 ? AppColors.secondaryColor : Colors.white),
      Icon(Icons.message_rounded,
          size: 27.sp,
          color: index == 1 ? AppColors.secondaryColor : Colors.white),
      Icon(Icons.account_circle_rounded,
          size: 27.sp,
          color: index == 0 ? AppColors.secondaryColor : Colors.white),
    ];

    final screen = [
      const ProfileGuestPage(),
      const AllDealsPage(
        serviceTitle: '',
        specializationId: 0,
      ),
      controller.typeuser == 2 ? MyOffersPage() : const AddDealPage(),
      ChatListScreen(),
      HomePage(
        onPersonIconPressed: () {
          setState(() {
            index = 0;
          });
        },
      ),
    ];

    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: index,
        fixedColor: AppColors.secondaryColor,
        unselectedItemColor: Colors.white,
        selectedLabelStyle:
            TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold),
        backgroundColor: AppColors.primaryColor,
        onTap: (index) {
          setState(() {
            this.index = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: items[4],
            label: 'الحساب',
          ),
          BottomNavigationBarItem(
            icon: items[3],
            label: 'المشاريع',
          ),
          BottomNavigationBarItem(
            icon: items[2],
            label: controller.typeuser == 2 ? 'عروضي' : 'إضافة',
          ),
          BottomNavigationBarItem(
            icon: items[1],
            label: 'الرسائل',
          ),
          BottomNavigationBarItem(
            icon: items[0],
            label: 'الرئيسية',
          ),
        ],
      ),
      body: screen[index],
    );
  }
}
