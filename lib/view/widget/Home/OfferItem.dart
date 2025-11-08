import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waslaa/controller/Home/MyDealsController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:http/http.dart' as http;

class OfferItem extends StatefulWidget {
  final Map<String, dynamic> offer;
  final int user;
  final int deal_id;
  final int status;
  const OfferItem(
      {required this.offer,
      required this.user,
      Key? key,
      required this.deal_id,
      required this.status})
      : super(key: key);

  @override
  _OfferItemState createState() => _OfferItemState();
}

class _OfferItemState extends State<OfferItem> {
  bool isLoading = false; // Loading state
  bool isAcceptLoading = false;
  bool isRejectLoading = false;
  bool isNegotiateLoading = false;

  @override
  Widget build(BuildContext context) {
    String convertTimeAgoToArabic(String timeAgoText) {
      if (timeAgoText.isEmpty) return 'غير محدد';

      List<String> parts = timeAgoText.split(' ');
      if (parts.length < 2) return 'غير محدد';

      int number = int.tryParse(parts[0]) ?? 0;
      String unit = parts[1];

      Map<String, String> singularUnits = {
        "second": "ثانية",
        "seconds": "ثانية",
        "minute": "دقيقة",
        "minutes": "دقيقة",
        "hour": "ساعة",
        "hours": "ساعة",
        "day": "يوم",
        "days": "يوم",
        "week": "أسبوع",
        "weeks": "أسبوع",
        "month": "شهر",
        "months": "شهر",
        "year": "سنة",
        "years": "سنة",
      };

      Map<String, String> dualUnits = {
        "second": "ثانيتين",
        "seconds": "ثانيتين",
        "minute": "دقيقتين",
        "minutes": "دقيقتين",
        "hour": "ساعتين",
        "hours": "ساعتين",
        "day": "يومين",
        "days": "يومين",
        "week": "أسبوعين",
        "weeks": "أسبوعين",
        "month": "شهرين",
        "months": "شهرين",
        "year": "سنتين",
        "years": "سنتين",
      };

      Map<String, String> pluralUnits = {
        "second": "ثوانٍ",
        "seconds": "ثوانٍ",
        "minute": "دقائق",
        "minutes": "دقائق",
        "hour": "ساعات",
        "hours": "ساعات",
        "day": "أيام",
        "days": "أيام",
        "week": "أسابيع",
        "weeks": "أسابيع",
        "month": "أشهر",
        "months": "أشهر",
        "year": "سنوات",
        "years": "سنوات",
      };

      String translatedUnit = singularUnits[unit] ?? unit;

      if (number == 1) {
        return "منذ $number $translatedUnit";
      } else if (number == 2) {
        return "منذ ${dualUnits[unit] ?? "$number $translatedUnit"}";
      } else if (number >= 3 && number <= 10) {
        return "منذ $number ${pluralUnits[unit] ?? translatedUnit}";
      }

      return "منذ $number $translatedUnit";
    }

    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      margin: EdgeInsets.symmetric(vertical: 10.h), // تباعد عمودي بين العناصر
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          GestureDetector(
            onTap: () {
              Get.toNamed("/UserProfilePage",
                  arguments: widget.offer['user_id']);
            },
            child: Row(
              textDirection: TextDirection.rtl,
              mainAxisSize: MainAxisSize.max,
              children: [
                IconButton(
                  icon: CircleAvatar(
                    radius: 25.r,
                    backgroundColor: AppColors.secondaryColor,
                    child: ClipOval(
                        child: (widget.offer['user_profile_image'] == null ||
                                widget.offer['user_profile_image'].isEmpty)
                            ? Icon(Icons.person,
                                size: 30.w, color: Colors.white) // أيقونة شخصية
                            : Image.network(
                                "https://wasla.icanforsoftware.com/${widget.offer['user_profile_image']}",
                                width: 55.w,
                                height: 55.w,
                                fit: BoxFit.cover,
                              )),
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: () {},
                ),
                SizedBox(width: 15.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Get.toNamed("/UserProfilePage",
                              arguments: widget.offer['user_id']);
                        },
                        child: Text(
                          widget.offer['user_name'] ?? '',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Get.toNamed("/UserProfilePage",
                              arguments: widget.offer['user_id']);
                        },
                        child: Text(
                          widget.offer['job_title'] ?? "", // تخصص مقدم العرض
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.textcolor,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // النجوم بحجم أصغر
                          Row(
                            children: [
                              for (int i = 0;
                                  i < widget.offer['rating']['stars']['full'];
                                  i++)
                                Icon(Icons.star,
                                    color: Colors.amber,
                                    size: 14.sp), // تصغير الأيقونات
                              for (int i = 0;
                                  i < widget.offer['rating']['stars']['half'];
                                  i++)
                                Icon(Icons.star_half,
                                    color: Colors.amber, size: 14.sp),
                              for (int i = 0;
                                  i < widget.offer['rating']['stars']['empty'];
                                  i++)
                                Icon(Icons.star_border,
                                    color: Colors.grey, size: 14.sp),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 10.w,
                      ),
                      GestureDetector(
                        onTap: () {
                          Get.toNamed("/UserProfilePage",
                              arguments: widget.offer['user_id']);
                        },
                        child: Text(
                          convertTimeAgoToArabic(widget.offer['date']),
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 15.h),
          if (widget.user == 0) ...[
            Text(
              widget.offer['request_description'] ?? '',
              style: TextStyle(fontSize: 14.sp, color: Colors.black54),
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis, // لإظهار نقاط عند وجود نص طويل
            ),
            SizedBox(height: 5.h),
          ] else if (widget.user == 1) ...[
            GestureDetector(
              onTap: () {
                Get.toNamed("/UserProfilePage",
                    arguments: widget.offer['user_id']);
              },
              child: Text(
                widget.offer['request_description'] ?? '',
                style: TextStyle(fontSize: 14.sp, color: Colors.black54),
                textAlign: TextAlign.right,
              ),
            ),
            SizedBox(height: 15.h),
          ],
          if (widget.user == 1) ...[
            Divider(color: Colors.grey[300]),
            SizedBox(height: 10.h),

            // عرض الميزانية والمدة
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoText(
                    " الميزانية:  ", "${widget.offer['cost'] ?? 'غير محدد'}\$"),
                _buildInfoText("مدة التنفيذ:  ",
                    "${widget.offer['deidline'] ?? 'غير محدد'} يوم"),
              ],
            ),
            SizedBox(height: 15.h),
            Divider(color: Colors.grey[300]),
            SizedBox(height: 10.h),

            // شرط حسب status
            if (widget.status != 2) ...[
              // الأزرار الأصلية
              Row(
                children: [
                  Expanded(
                    child: _buildTransparentIconButton(
                      label: "قبول",
                      icon: Icons.check,
                      color: Colors.green,
                      isLoading: isAcceptLoading,
                      onPressed: () async {
                        setState(() => isAcceptLoading = true);
                        await acceptRequest(widget.deal_id, widget.offer['id']);
                        setState(() => isAcceptLoading = false);
                      },
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: _buildTransparentIconButton(
                      label: "تفاوض",
                      icon: Icons.chat,
                      color: Colors.blue,
                      isLoading: isNegotiateLoading,
                      onPressed: () async {
                        setState(() => isNegotiateLoading = true);
                        await chick_chit(
                          widget.deal_id,
                          widget.offer['user_id'],
                          widget.offer['user_name'],
                          widget.offer['user_id'],
                          widget.deal_id,
                          widget.offer['user_profile_image'] ?? "",
                        );
                        setState(() => isNegotiateLoading = false);
                      },
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: _buildTransparentIconButton(
                      label: "رفض",
                      icon: Icons.close,
                      color: Colors.red,
                      isLoading: isRejectLoading,
                      onPressed: () async {
                        setState(() => isRejectLoading = true);
                        await rejectRequest(widget.offer['id']);
                        setState(() => isRejectLoading = false);
                      },
                    ),
                  ),
                ],
              ),
            ] else ...[
              // الأزرار الجديدة عند status = 2
              Column(
                crossAxisAlignment:
                    CrossAxisAlignment.stretch, // تخلي العناصر تتمدد لأقصى عرض
                children: [
                  _buildTransparentIconButton(
                    label: "تم تنفيذ المشروع",
                    icon: Icons.check_circle,
                    color: Colors.green,
                    isLoading: isAcceptLoading,
                    onPressed: () async {
                      setState(() => isAcceptLoading = true);
                      await markProjectAsCompleted(
                          context, widget.deal_id, widget.offer);
                      setState(() => isAcceptLoading = false);
                    },
                  ),
                  SizedBox(height: 10.h),
                  _buildTransparentIconButton(
                    label: "${widget.offer['user_name']}  التحدث مع ",
                    icon: Icons.chat,
                    color: Colors.blue,
                    isLoading: isNegotiateLoading,
                    onPressed: () async {
                      setState(() => isNegotiateLoading = true);
                      await chick_chit(
                        widget.deal_id,
                        widget.offer['user_id'],
                        widget.offer['user_name'],
                        widget.offer['user_id'],
                        widget.deal_id,
                        widget.offer['user_profile_image'] ?? "",
                      );
                      setState(() => isNegotiateLoading = false);
                    },
                  ),
                  SizedBox(height: 10.h),
                  _buildTransparentIconButton(
                    label: "رفض استكمال المشروع",
                    icon: Icons.cancel,
                    color: Colors.red,
                    isLoading: isRejectLoading,
                    onPressed: () async {
                      final reason = await showRejectProjectDialog(
                        context,
                        widget.offer['user_name'],
                        widget.offer['user_profile_image'],
                      );

                      if (reason != null) {
                        setState(() => isRejectLoading = true);

                        await rejectProjectContinuation(
                          offerId: widget.deal_id,
                          reason: reason,
                          context: context,
                        );

                        setState(() => isRejectLoading = false);
                      }
                    },
                  ),
                ],
              )
            ]
          ]
        ],
      ),
    );
  }

  Widget _buildInfoText(String label, String value) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: label,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textcolorhome,
              ),
            ),
            TextSpan(
              text: value,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.normal,
                color: AppColors.textcolor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransparentIconButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    required bool isLoading,
  }) {
    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color.withOpacity(0.6)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        padding: EdgeInsets.symmetric(vertical: 10.h),
        backgroundColor: color.withOpacity(0.05),
      ),
      child: isLoading
          ? SizedBox(
              width: 18.w,
              height: 18.h,
              child: CircularProgressIndicator(
                color: color,
                strokeWidth: 2,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18.sp),
                SizedBox(width: 6.w),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
    );
  }
}

Future<void> rejectRequest(int requestId) async {
  MyDealsController controller = Get.put(MyDealsController());
  SharedPreferences prefs = await SharedPreferences.getInstance();
  final String token = prefs.getString('token') ?? '';

  final String apiUrl =
      "https://wasla.icanforsoftware.com/api/reject/reqest/$requestId?api_password=AHMED\$2024";

  try {
    final response = await http.get(Uri.parse(apiUrl), headers: {
      'Authorization': 'Bearer $token', // Use the actual token
      'Accept': 'application/json',
    });

    if (response.statusCode == 200) {
      controller.fetchDeals();
      Get.back();
      Get.snackbar("نجاح", "تم رفض الطلب بنجاح",
          backgroundColor: Colors.green, colorText: Colors.white);
    } else {
      Get.snackbar("خطأ", "فشل في رفض الطلب: ${response.body}",
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  } catch (e) {
    Get.snackbar("خطأ", "حدث خطأ أثناء الاتصال بالسيرفر: $e",
        backgroundColor: Colors.red, colorText: Colors.white);
    print(token);
  }
}

Future<void> acceptRequest(int dealId, int requestId) async {
  final MyDealsController myDealsController = Get.put(MyDealsController());
  SharedPreferences prefs = await SharedPreferences.getInstance();
  final String token = prefs.getString('token') ?? '';

  if (token.isEmpty) {
    _showSnackbar(
        "خطأ", "المستخدم غير مسجل الدخول. يرجى تسجيل الدخول والمحاولة مجددًا.",
        isSuccess: false);
    return;
  }

  final String apiUrl =
      "https://wasla.icanforsoftware.com/api/open/deal?api_password=AHMED\$2024";

  try {
    var request = http.MultipartRequest('POST', Uri.parse(apiUrl));
    request.headers['Authorization'] = 'Bearer $token';
    request.fields['deal_id'] = dealId.toString();
    request.fields['request_id'] = requestId.toString();
    request.fields['broker_code'] = "08644823";

    var response = await request.send();
    var responseBody = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      myDealsController.fetchDeals();
      Get.back();
      _showSnackbar("نجاح", "تم قبول العرض بنجاح", isSuccess: true);
    } else {
      Get.toNamed("/BalancePage");
      _handleErrorResponse(response.statusCode, responseBody);
    }
  } catch (e) {
    _showSnackbar("خطأ", "حدث خطأ أثناء الاتصال بالسيرفر: ${e.toString()}",
        isSuccess: false);
  }
}

void _handleErrorResponse(int statusCode, String responseBody) {
  try {
    var jsonResponse = json.decode(responseBody);
    String errorMessage = jsonResponse['message'] ?? "خطأ غير معروف";

    _showSnackbar("خطأ", errorMessage, isSuccess: false);
  } catch (e) {
    _showSnackbar("خطأ", responseBody, isSuccess: false);
  }
}

/// 📌 **دالة مخصصة لعرض الإشعارات بنفس التنسيق**
void _showSnackbar(String title, String message, {required bool isSuccess}) {
  Get.snackbar(
    title,
    message,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: isSuccess ? Colors.green : Colors.red,
    titleText: Text(
      title,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.white,
        fontSize: 15.sp, // استخدم screenutil لضبط الحجم إذا كان مفعلاً
      ),
      textDirection: TextDirection.rtl,
    ),
    messageText: Text(
      message,
      style: TextStyle(color: Colors.white, fontSize: 13.sp),
      textDirection: TextDirection.rtl,
    ),
  );
}

Future<void> chick_chit(int deal_Id, int requestId, String freelancerName,
    int freelancerId, int dealId, String freelancerImage) async {
  MyDealsController controller = Get.put(MyDealsController());
  SharedPreferences prefs = await SharedPreferences.getInstance();
  final String token = prefs.getString('token') ?? '';

  final String apiUrl =
      "https://wasla.icanforsoftware.com/api/chat/check/$requestId/$deal_Id?api_password=AHMED\$2024";

  try {
    final response = await http.get(Uri.parse(apiUrl), headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      final int userId = prefs.getInt('userId') ?? 0;

      if (responseData['chat_id'] != null) {
        int chatId = responseData['chat_id'];

        Get.toNamed('/ChatScreen', arguments: {
          'userId': userId,
          'freelancerName': freelancerName,
          'chatId': chatId, // استخدام الـ chatId الفعلي بدلاً من القيمة الثابتة
          'recipientId': freelancerId,
          'dealId': dealId,
          'freelancerImage': "$freelancerImage",
        });
        print(requestId);
        print(deal_Id);
      } else {
        Get.toNamed('/ChatScreen', arguments: {
          'userId': userId,
          'freelancerName': freelancerName,
          'chatId': 2000000000000000000,
          'recipientId': freelancerId,
          'dealId': dealId,
          'freelancerImage': "$freelancerImage",
        });
        print(requestId);
        print(deal_Id);
      }
      print(responseData['chat_id']);
      print(requestId);
      print(deal_Id);
      controller.fetchDeals();
    } else {
      final responseData = jsonDecode(response.body);
      final int userId = prefs.getInt('userId') ?? 0;
      Get.toNamed('/ChatScreen', arguments: {
        'userId': userId,
        'freelancerName': freelancerName,
        'chatId': 2000000000000000000,
        'recipientId': freelancerId,
        'dealId': dealId,
        'freelancerImage': "$freelancerImage",
      });
      controller.fetchDeals();
      print("requestId = $requestId");
      print("deal_Id=$deal_Id");
    }
  } catch (e) {
    Get.snackbar("خطأ", "حدث خطأ أثناء الاتصال بالسيرفر: $e",
        backgroundColor: Colors.red, colorText: Colors.white);
  }
}

Future<void> markProjectAsCompleted(
    BuildContext context, int deal_id, Map offer) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  final String token = prefs.getString('token') ?? '';
  final String brokerCode =
      prefs.getString('brokerCode') ?? '08644823'; // أو أي كود صحيح تعرفه
  final int dealId = deal_id;

  final response = await http.post(
    Uri.parse('https://wasla.icanforsoftware.com/api/close/deal'),
    headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    },
    body: {
      'api_password': 'AHMED\$2024',
      'broker_code': brokerCode,
      'deal_id': dealId.toString(),
    },
  );

  if (response.statusCode == 200) {
    final rating = await showRatingDialog(
      context,
      offer['user_name'],
      offer['user_profile_image'] ?? '',
    );

    if (rating != null && rating > 0) {
      await ratinuser(
        userId: offer['user_id'],
        ratingValue: rating,
      );
    }
  } else {
    print('فشل في تنفيذ المشروع: ${response.statusCode}');
    print('الرد: ${response.body}');
    print('sending request with:');
    print('token: $token');
    print('brokerCode: $brokerCode');
    print('dealId: $dealId');
  }
}

Future<void> rejectProjectContinuation({
  required int offerId,
  required String reason,
  required BuildContext context,
}) async {
  try {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final String token = prefs.getString('token') ?? '';

    final url = Uri.parse(
      'https://wasla.icanforsoftware.com/api/cancel/deal/request',
    );

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "api_password": "AHMED\$2024",
        "deal_id": offerId,
        "reason": reason,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final message = data['message'];
      _showSnackbar("نجاح", message, isSuccess: true);
    } else {
      final data = jsonDecode(response.body);
      final message = data['message'];
      throw Exception(message);
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('حدث خطأ أثناء رفض المشروع: ${e.toString()}'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

Future<int?> showRatingDialog(
    BuildContext context, String userName, String userImageUrl) async {
  int selectedRating = 0;

  return showDialog<int>(
    context: context,
    barrierDismissible: true,
    builder: (context) {
      return AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
              ),
              child: CircleAvatar(
                radius: 40,
                backgroundImage: NetworkImage(
                    "https://wasla.icanforsoftware.com$userImageUrl"),
                onBackgroundImageError: (_, __) =>
                    const Icon(Icons.person, size: 40),
                backgroundColor: Colors.grey[200],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              userName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            const Text(
              "من فضلك قيّم تجربتك مع هذا المستخدم",
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            StatefulBuilder(
              builder: (context, setState) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setState(() => selectedRating = index + 1),
                      child: Icon(
                        index < selectedRating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 30,
                      ),
                    );
                  }),
                );
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                label: const Text(
                  "تأكيد التقييم",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: AppColors.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context, selectedRating);
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> ratinuser({
  required int userId,
  required int ratingValue,
}) async {
  final MyDealsController myDealsController = Get.put(MyDealsController());

  SharedPreferences prefs = await SharedPreferences.getInstance();
  final String token = prefs.getString('token') ?? '';
  const String url =
      "https://wasla.icanforsoftware.com/api/rating/user?api_password=AHMED\$2024";

  try {
    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'userId': userId,
        'rating': ratingValue,
      }),
    );

    if (response.statusCode == 200) {
      myDealsController.fetchDeals();
      Get.back();
      final data = jsonDecode(response.body);
      print("✅ Success: ${data['message']}");
    } else {
      print("❌ Failed: ${response.statusCode} - ${response.body}");
    }
  } catch (e) {
    print("⚠️ Exception: $e");
  }
}

Future<String?> showRejectProjectDialog(
    BuildContext context, String userName, String userImageUrl) async {
  TextEditingController reasonController = TextEditingController();

  return showDialog<String>(
    context: context,
    barrierDismissible: true,
    builder: (context) {
      return Directionality(
        // لدعم الكتابة من اليمين لليسار
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          contentPadding: const EdgeInsets.all(20),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
                ),
                child: CircleAvatar(
                  radius: 40,
                  backgroundImage: NetworkImage(
                      "https://wasla.icanforsoftware.com$userImageUrl"),
                  onBackgroundImageError: (_, __) =>
                      const Icon(Icons.person, size: 40),
                  backgroundColor: Colors.grey[200],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                userName,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              const SizedBox(height: 10),
              const Text(
                "هل أنت متأكد أنك تريد رفض استكمال المشروع مع هذا المستخدم؟",
                style: TextStyle(fontSize: 16, color: Colors.black87),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "يرجى إضافة سبب الرفض",
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: reasonController,
                textDirection: TextDirection.rtl, // الكتابة من اليمين لليسار
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "أدخل السبب هنا...",
                  hintTextDirection: TextDirection.rtl,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "يرجى العلم أن الدعم الفني سيقوم بالنظر في طلبك وسيتم الرد عليك في أقرب وقت ممكن.",
                style: TextStyle(fontSize: 14, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final reason = reasonController.text.trim();
                    if (reason.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("يرجى إدخال سبب الرفض."),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                      return;
                    }
                    Navigator.pop(context, reason);
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Colors.redAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "رفض استكمال المشروع",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
