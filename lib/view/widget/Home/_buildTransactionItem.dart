import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class TransactionItem extends StatefulWidget {
  final String title;
  final String amount;
  final String realAmount;
  final String date;
  final String time;
  final String status;
  final IconData icon;
  final Color color;
  final String way;
  final String file;

  const TransactionItem({
    Key? key,
    required this.title,
    required this.amount,
    required this.realAmount,
    required this.date,
    required this.time,
    required this.status,
    required this.icon,
    required this.color,
    required this.way,
    required this.file,
  }) : super(key: key);

  @override
  State<TransactionItem> createState() => _TransactionItemState();
}

class _TransactionItemState extends State<TransactionItem> {
  bool showMore = false;

  void _toggleDetails() {
    setState(() {
      showMore = !showMore;
    });
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.grey[600], size: 18.sp),
        SizedBox(width: 6.w),
        Text(
          label,
          style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
        ),
        SizedBox(width: 4.w),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.black,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 15.h),
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Main Info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(widget.icon, color: widget.color, size: 22.sp),
                  SizedBox(width: 10.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 5.h),
                      Text(
                        widget.date,
                        style:
                            TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
                      ),
                      SizedBox(height: 5.h),
                      Text(
                        widget.time,
                        style:
                            TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    widget.amount,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: widget.color,
                    ),
                  ),
                  SizedBox(height: 15.h),
                  Text(
                    widget.status,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color:
                          widget.status == 'تم' ? Colors.green : Colors.orange,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Show More Button
          SizedBox(height: 10.h),
          TextButton(
            onPressed: _toggleDetails,
            child: Text(
              showMore ? 'إخفاء التفاصيل' : 'عرض المزيد',
              style: TextStyle(fontSize: 14.sp, color: Colors.blue),
            ),
          ),

          // Expanded Details
          if (showMore) ...[
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow(
                      Icons.payment, "الطريقة المستخدمة:", widget.way),
                  SizedBox(height: 8.h),
                  _buildDetailRow(Icons.attach_money, "المبلغ:", widget.amount),
                  SizedBox(height: 8.h),
                  _buildDetailRow(
                      Icons.money_off, "المبلغ بعد الخصم:", widget.realAmount),
                  if (widget.way == "manually" && widget.file.isNotEmpty) ...[
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Icon(Icons.insert_drive_file,
                            color: Colors.grey[600], size: 18.sp),
                        SizedBox(width: 6.w),
                        Text(
                          "الملف:",
                          style: TextStyle(
                              fontSize: 14.sp, color: Colors.grey[600]),
                        ),
                        SizedBox(width: 5.w),
                        GestureDetector(
                          onTap: () async {
                            final url =
                                'https://wasla.icanforsoftware.com/${widget.file}';
                            if (await canLaunchUrl(Uri.parse(url))) {
                              await launchUrl(Uri.parse(url),
                                  mode: LaunchMode.externalApplication);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('تعذر فتح الملف')),
                              );
                            }
                          },
                          child: Text(
                            "اضغط هنا",
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.blue,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
