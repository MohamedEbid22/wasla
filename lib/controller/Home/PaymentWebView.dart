import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waslaa/controller/Home/BalanceController.dart';
import 'package:waslaa/core/constant/Colors.dart';

class PaymentWebView extends StatefulWidget {
  const PaymentWebView({Key? key, required String iframeUrl}) : super(key: key);

  @override
  _PaymentWebViewState createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<PaymentWebView> {
  late InAppWebViewController webViewController;
  late WebUri webUrl;

  @override
  void initState() {
    super.initState();

    // Retrieve iframeUrl from Get.arguments
    String iframeUrl = Get.arguments['iframeUrl'];
    webUrl = WebUri.uri(Uri.parse(iframeUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryColor,
        centerTitle: true,
        title: Text(
          "إتمام الدفع",
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: InAppWebView(
        initialUrlRequest: URLRequest(url: webUrl),
        onWebViewCreated: (controller) {
          webViewController = controller;
        },
        onReceivedServerTrustAuthRequest: (controller, challenge) async {
          return ServerTrustAuthResponse(
              action: ServerTrustAuthResponseAction.PROCEED);
        },
        onLoadStart: (controller, url) {
          print('Page started loading: $url');
        },
        onLoadStop: (controller, url) async {
          print('✅ Page finished loading: $url');
          BalanceController controller = Get.put(BalanceController());
          if (url != null && url.toString().contains("success=true")) {
            Get.back();
            controller.fetchBalance();
            controller.fetchTransactions();
            Get.snackbar(
              "ناجح",
              "تم الشحن بنجاح",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              titleText: Text(
                "ناجح",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 15.sp,
                ),
                textDirection: TextDirection.rtl,
              ),
              messageText: Text(
                "تم الشحن بنجاح",
                style: TextStyle(color: Colors.white, fontSize: 13.sp),
                textDirection: TextDirection.rtl,
              ),
            );
          } else if (url != null &&
              url.toString().contains("error_occured=true")) {
            Get.back();
            String errorMessage =
                Uri.parse(url.toString()).queryParameters['data.message'] ??
                    "خطأ غير محدد";
            Get.snackbar(
              "خطأ",
              errorMessage,
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red,
              titleText: Text(
                "خطأ",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 15.sp,
                ),
                textDirection: TextDirection.rtl,
              ),
              messageText: Text(
                errorMessage,
                style: TextStyle(color: Colors.white, fontSize: 13.sp),
                textDirection: TextDirection.rtl,
              ),
            );
            // تأجيل العودة للصفحة السابقة إذا كان هناك خطأ
            print("❌ Payment failed: $errorMessage");
          } else {
            print("");
          }
        },
        onLoadError: (controller, url, code, message) {
          print('Error: $message');
        },
        onLoadHttpError: (controller, url, code, message) {
          print('HTTP Error: $message');
        },
        onProgressChanged: (controller, progress) {
          print('Loading progress: $progress%');
        },
      ),
    );
  }
}
