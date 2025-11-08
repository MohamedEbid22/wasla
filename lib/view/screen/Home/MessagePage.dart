import 'dart:convert';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:http/http.dart' as http;
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import 'package:waslaa/controller/Home/ProfileOWNPageController.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/core/function/date.dart';
import 'package:waslaa/core/function/showSnackbar.dart';

class ChatListScreen extends StatefulWidget {
  @override
  _ChatListScreenState createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  List<Map<String, dynamic>> chats = [];
  List<Map<String, dynamic>> filteredChats = [];
  TextEditingController searchController = TextEditingController();
  bool isLoading = true;
  int userId = 0;
  ProfileOwnPageController controller = Get.put(ProfileOwnPageController());

  @override
  void initState() {
    super.initState();
    fetchChats();
    getToken();
  }

  Future<void> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    try {
      String? token =
          await FirebaseMessaging.instance.getToken(); // استخدم await
      print("========================================");
      print("FCM Token: $token");
      print("========================================");
    } catch (e) {
      print("Error getting FCM Token: $e");
    }
    controller.userType.value = prefs.getString('usertype') ?? '';

    // تحديد قيمة typeuser بناءً على userType
    if (controller.userType.value == 'FREALANCER_USER' ||
        controller.userType.value == 'CRAFTSMAN_USER') {
      controller.typeuser.value = 2;
    } else if (controller.userType.value == 'CLIENT_USER') {
      controller.typeuser.value = 1;
    } else {
      controller.typeuser.value = 0;
    }
  }

  Future<void> fetchChats() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    userId = prefs.getInt('userId') ?? 0;

    if (token == null) {
      print('Token not found');
      setState(() {
        isLoading = false;
      });
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(
            "https://wasla.icanforsoftware.com/api/chats?api_password=AHMED\$2024"),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        var chatData = data['chat_data'] as List;

        setState(() {
          chats = chatData.map((chat) {
            return {
              "chat_id": chat['chat_id'],
              "deal_id": chat['deal_id'],
              "DealName": chat['deal_title'] ?? "",
              "user_id": chat['user_id'],
              "FreelancerName": chat['user_name'] ?? "Unknown",
              "profileImage": chat['profile_image'],
              "lastMessage": chat['last_message'] ?? "",
              "lastMessageTime": chat['last_message_time'] ?? "",
              "unreadCount": chat['unread_count'] ?? 0,
              "status": chat['status'] ?? ""
            };
          }).toList();

          filteredChats = List.from(chats);
          isLoading = false;
        });
      } else {
        print("Failed to load chats: ${response.body}");
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching chats: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  void filterChats(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredChats = List.from(chats);
      } else {
        filteredChats = chats
            .where((chat) =>
                chat["DealName"]!.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  String truncateText(String text, {int maxLength = 30}) {
    return text.length > maxLength
        ? '${text.substring(0, maxLength)}...'
        : text;
  }

  Future<void> _refreshChats() async {
    await fetchChats(); // Refresh chats
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "المحادثات",
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColors.primaryColor,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshChats,
        color: AppColors.primaryColor,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(8.0.sp),
              child: TextField(
                textAlign: TextAlign.right,
                controller: searchController,
                onChanged: filterChats,
                decoration: InputDecoration(
                  hintText: "ابحث عن محادثة",
                  hintTextDirection: TextDirection.rtl,
                  filled: true,
                  fillColor: const Color.fromARGB(255, 236, 236, 236),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.secondaryColor,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: Color.fromARGB(255, 236, 236, 236),
                    ),
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: AppColors.secondaryColor,
                    ),
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                ),
              ),
            ),

            /// تحقق من حالة المستخدم
            controller.typeuser == 0
                ? Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_rounded,
                            size: 80.sp,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 20.h),
                          Text(
                            'لا توجد محادثه ',
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textcolorhome,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10.w),
                            child: Text(
                              'لتتمكن من عرض المحادثه، يجب عليك تسجيل الدخول أولاً.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: AppColors.textcolorhome.withOpacity(0.7),
                              ),
                            ),
                          ),
                          SizedBox(height: 30.h),
                          ElevatedButton(
                            onPressed: () {
                              Get.toNamed("/LoginScreen");
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.secondaryColor,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 30.w, vertical: 12.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25.r),
                              ),
                            ),
                            child: Text(
                              'تسجيل الدخول',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : isLoading
                    ? Expanded(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SpinKitFadingCircle(
                                color: AppColors.primaryColor,
                                size: 50.sp,
                              ),
                              SizedBox(height: 20.h),
                            ],
                          ),
                        ),
                      )
                    : Expanded(
                        child: ListView.builder(
                          itemCount: filteredChats.length,
                          itemBuilder: (context, index) {
                            final chat = filteredChats[index];
                            // ... بقية كود عنصر المحادثة كما هو ...

                            return Directionality(
                              textDirection: TextDirection.rtl,
                              child: InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ChatScreen(
                                        userId: userId,
                                        freelancerName:
                                            chat["FreelancerName"] ?? "Unknown",
                                        chatId: chat["chat_id"] ?? 0,
                                        recipientId: chat["user_id"] ?? 0,
                                        dealId: chat["deal_id"] ?? 0,
                                        freelancerimage:
                                            chat["profileImage"] ?? "",
                                        chat_stuta: chat["status"] ?? "",
                                      ),
                                    ),
                                  ).then((_) {
                                    setState(() {
                                      filteredChats[index]["unreadCount"] = 0;
                                    });
                                  });
                                },
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12.w, vertical: 10.h),
                                  child: Row(
                                    children: [
                                      // صورة البروفايل
                                      CircleAvatar(
                                        radius: 28.r,
                                        backgroundColor: Colors.white,
                                        child: CircleAvatar(
                                          radius: 26.r,
                                          backgroundImage: (chat[
                                                          "profileImage"] ??
                                                      "")
                                                  .isNotEmpty
                                              ? NetworkImage(
                                                  "https://wasla.icanforsoftware.com/${chat["profileImage"]}")
                                              : null,
                                          backgroundColor:
                                              (chat["profileImage"] ?? "")
                                                      .isEmpty
                                                  ? AppColors.secondaryColor
                                                  : Colors.transparent,
                                          child: (chat["profileImage"] ?? "")
                                                  .isEmpty
                                              ? Icon(Icons.person,
                                                  size: 28.w,
                                                  color: Colors.white)
                                              : null,
                                        ),
                                      ),
                                      SizedBox(width: 12.w),

                                      // بيانات المستخدم والرسالة
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // الاسم + التوقيت
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    chat["DealName"] ?? "",
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 16.sp,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                Text(
                                                  formatMessageTime(
                                                      chat["lastMessageTime"] ??
                                                          ""),
                                                  style: TextStyle(
                                                      fontSize: 12.sp,
                                                      color: Colors.grey),
                                                ),
                                              ],
                                            ),

                                            SizedBox(height: 6.h),

                                            // آخر رسالة وعدد غير المقروء
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    truncateText(
                                                        chat["lastMessage"] ??
                                                            ""),
                                                    style: TextStyle(
                                                        fontSize: 14.sp,
                                                        color: Colors.black87),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                if (chat["unreadCount"] > 0)
                                                  Container(
                                                    padding:
                                                        EdgeInsets.all(6.w),
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: AppColors
                                                          .secondaryColor,
                                                    ),
                                                    child: Text(
                                                      chat["unreadCount"]
                                                          .toString(),
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 12.sp,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ],
        ),
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final int userId;
  final int recipientId;
  final int chatId;
  final int dealId;
  final String freelancerName;
  final String freelancerimage;
  final String chat_stuta;

  const ChatScreen({
    Key? key,
    required this.userId,
    required this.freelancerName,
    required this.chatId,
    required this.recipientId,
    required this.dealId,
    required this.freelancerimage,
    required this.chat_stuta,
  }) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> messages = [];
  bool isLoading = true;
  bool isSending = false;
  int? dealStatus;
  File? selectedFile;

  @override
  void initState() {
    super.initState();
    fetchMessages().then((_) => _scrollToBottom());
    _setupPusher();
  }

  final PusherChannelsFlutter _pusher = PusherChannelsFlutter();

  void _setupPusher() async {
    try {
      await _pusher.init(
        apiKey: 'c0c93ca036d891c6be29',
        cluster: 'eu',
      );

      await _pusher.subscribe(channelName: 'chat-channel.${widget.chatId}');

      _pusher.onEvent = (PusherEvent event) async {
        if (event.eventName == 'message.sent' && event.data != null) {
          final data = jsonDecode(event.data);

          if (data['user_id_from'] != widget.userId) {
            await _pusher.unsubscribe(
                channelName: 'chat-channel.${widget.chatId}');
            await _pusher.subscribe(
                channelName: 'chat-channel.${widget.chatId}');

            setState(() {
              messages.add({
                "message": data['message'],
                "isMine": false,
                "time": formatTime(DateTime.now().toLocal()),
              });
            });

            _scrollToBottom();
          }
        }
      };

      await _pusher.connect();
    } catch (e) {
      print("Error setting up Pusher: $e");
    }
  }

  Future<void> sendMessage() async {
    if (_controller.text.trim().isEmpty && selectedFile == null) return;

    setState(() => isSending = true);

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    String message = _controller.text.trim();
    String messageId = Uuid().v4();
    _controller.clear();

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
            "https://wasla.icanforsoftware.com/api/send-message?api_password=AHMED\$2024"),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.fields['user_id_to'] = widget.recipientId.toString();
      request.fields['message'] = message;
      request.fields['deal_id'] = widget.dealId.toString();
      request.fields['message_id'] = messageId;

      if (selectedFile != null) {
        request.files.add(
            await http.MultipartFile.fromPath('files[]', selectedFile!.path));
      }

      var response = await request.send();

      if (selectedFile != null) {
        request.files.add(
            await http.MultipartFile.fromPath('files[]', selectedFile!.path));
      }

// بعد إرسال الرسالة:
      if (response.statusCode == 200) {
        setState(() {
          messages.add({
            "message_id": messageId,
            "message": selectedFile != null
                ? selectedFile!.path.split('/').last
                : message,
            "isMine": true,
            "time": formatTime(DateTime.now().toLocal()),
            "files": selectedFile != null
                ? [
                    {"file_name": selectedFile!.path}
                  ]
                : [],
          });
          if (selectedFile != null) {
            selectedFile = null; // Clear the selected file after sending
          }
        });
      }
    } catch (e) {
      print("Error sending message: $e");
    } finally {
      setState(() => isSending = false);
    }
  }

  String formatTime(DateTime dateTime) {
    return "${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}";
  }

  Future<void> fetchMessages() async {
    setState(() => isLoading = true);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    try {
      final response = await http.get(
        Uri.parse(
            "https://wasla.icanforsoftware.com/api/chat/messages/${widget.chatId}?api_password=AHMED\$2024"),
        headers: {
          'Authorization': 'Bearer $token',
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> fetchedMessages = data["messages"];

        setState(() {
          if (fetchedMessages.isNotEmpty) {
            dealStatus = fetchedMessages[0]["deal_status"];
          }

          messages = fetchedMessages.map((msg) {
            return {
              "message": msg["message"],
              "isMine": msg["sender_id"] == widget.userId,
              "time": msg["time"],
              "files": msg["files"], // Add files to message data
            };
          }).toList();
        });
      } else {
        print("Failed to load messages: ${response.body}");
      }
    } catch (e) {
      print("Error fetching messages: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _scrollToBottom() {
    Future.delayed(Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _pusher.unsubscribe(channelName: 'chat-channel.${widget.chatId}');
    _pusher.disconnect();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              widget.freelancerName,
              style: TextStyle(
                fontSize: 15.sp,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 8.sp),
            GestureDetector(
              onTap: () {
                Get.toNamed("/UserProfilePage", arguments: widget.recipientId);
              },
              child: CircleAvatar(
                radius: 22.r,
                backgroundColor: AppColors.secondaryColor,
                child: CircleAvatar(
                  radius: 20.r,
                  backgroundImage: (widget.freelancerimage ?? "").isNotEmpty
                      ? NetworkImage(
                          "https://wasla.icanforsoftware.com/${widget.freelancerimage}")
                      : null,
                  backgroundColor: (widget.freelancerimage ?? "").isEmpty
                      ? AppColors.secondaryColor
                      : Colors.transparent,
                  child: (widget.freelancerimage ?? "").isEmpty
                      ? Icon(Icons.person, size: 30.w, color: Colors.white)
                      : null,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primaryColor,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Expanded(
            child: isLoading
                ? Center(
                    child: SpinKitFadingCircle(
                      color: AppColors.primaryColor,
                      size: 50.sp,
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final messageData = messages[index];
                      final message = messageData["message"];
                      final isMine = messageData["isMine"];
                      final files = messageData["files"];

                      return Padding(
                        padding: EdgeInsets.all(8.0.sp),
                        child: Align(
                          alignment: isMine
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            padding: EdgeInsets.all(10.sp),
                            decoration: BoxDecoration(
                              color: isMine
                                  ? AppColors.secondaryColor
                                  : Color(0xFFB2B2B2),
                              borderRadius: BorderRadius.circular(10.sp),
                            ),
                            child: Column(
                              crossAxisAlignment: isMine
                                  ? CrossAxisAlignment.end
                                  : CrossAxisAlignment.start,
                              children: [
                                if (message != null &&
                                    message.trim().isNotEmpty) ...[
                                  Text(
                                    message,
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  SizedBox(height: 5.h),
                                ],
                                if (files != null && files.isNotEmpty)
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: files.map<Widget>((file) {
                                      final fileName =
                                          file["file_name"].split('/').last;
                                      final fileUrl =
                                          "https://wasla.icanforsoftware.com${file["file_name"]}";
                                      final extension = fileName
                                          .split('.')
                                          .last
                                          .toLowerCase();

                                      return Padding(
                                        padding: EdgeInsets.only(top: 8.sp),
                                        child: GestureDetector(
                                          onTap: () async {
                                            if (await canLaunchUrl(
                                                Uri.parse(fileUrl))) {
                                              await launchUrl(
                                                  Uri.parse(fileUrl),
                                                  mode: LaunchMode
                                                      .externalApplication);
                                            }
                                          },
                                          child: extension.contains("jpg") ||
                                                  extension.contains("jpeg") ||
                                                  extension.contains("png") ||
                                                  extension.contains("gif")
                                              ? ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.r),
                                                  child: CachedNetworkImage(
                                                    imageUrl: fileUrl,
                                                    height: 200.h,
                                                    width: 200.w,
                                                    fit: BoxFit.cover,
                                                    placeholder: (context,
                                                            url) =>
                                                        Center(
                                                            child:
                                                                CircularProgressIndicator()),
                                                    errorWidget:
                                                        (context, url, error) =>
                                                            Icon(Icons.error),
                                                  ),
                                                )
                                              : extension.contains("mp4") ||
                                                      extension
                                                          .contains("mov") ||
                                                      extension
                                                          .contains("avi") ||
                                                      extension.contains("mkv")
                                                  ? Container(
                                                      height: 200.h,
                                                      width: 200.w,
                                                      color: Colors.black12,
                                                      child: Center(
                                                        child: Icon(
                                                            Icons
                                                                .play_circle_fill,
                                                            size: 50.sp,
                                                            color:
                                                                Colors.white),
                                                      ),
                                                    )
                                                  : Row(
                                                      children: [
                                                        Icon(
                                                            Icons
                                                                .insert_drive_file,
                                                            color: Colors.white,
                                                            size: 18.sp),
                                                        SizedBox(width: 5.w),
                                                        Expanded(
                                                          child: Text(
                                                            fileName,
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .white,
                                                                fontSize: 12.sp,
                                                                decoration:
                                                                    TextDecoration
                                                                        .underline),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                SizedBox(height: 5.h),
                                Text(
                                  messageData["time"],
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
          ),
          Padding(
            padding: EdgeInsets.all(8.sp),
            child: Column(
              children: [
                if (selectedFile != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      "Selected file: ${selectedFile!.path.split('/').last}",
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                Row(
                  children: [
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Expanded(
                        child: TextFormField(
                          controller: _controller,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: "اكتب رسالة",
                            hintStyle: TextStyle(fontWeight: FontWeight.bold),
                            filled: true,
                            fillColor: const Color.fromARGB(172, 240, 240, 240),
                            enabledBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: Colors.white),
                              borderRadius: BorderRadius.circular(15.r),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                  color: AppColors.secondaryColor),
                              borderRadius: BorderRadius.circular(15.r),
                            ),
                          ),
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: const Color.fromARGB(255, 98, 98, 98),
                          ),
                          cursorColor: const Color.fromARGB(255, 98, 98, 98),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.sp),
                    IconButton(
                      icon: Icon(
                        Icons.attach_file,
                        color: dealStatus == 2 && widget.chat_stuta == "open"
                            ? AppColors.secondaryColor
                            : Colors.grey,
                      ),
                      onPressed: () async {
                        if (dealStatus == 2) {
                          final result = await FilePicker.platform.pickFiles();
                          if (result != null) {
                            setState(() {
                              selectedFile = File(result.files.single.path!);
                            });
                          }
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "يجب الموافقة على العرض بينكم لتتمكنوا من إرفاق الملفات",
                                style: TextStyle(fontWeight: FontWeight.bold),
                                textAlign: TextAlign.end,
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                    ),
                    SizedBox(width: 8.sp),
                    isSending
                        ? SpinKitFadingCircle(
                            color: AppColors.secondaryColor,
                            size: 35.sp,
                          )
                        : IconButton(
                            icon: Icon(
                              Icons.send,
                              color: AppColors.secondaryColor,
                            ),
                            onPressed: () {
                              if (widget.chat_stuta == 'open') {
                                sendMessage();
                                print(widget.chat_stuta);
                              } else {
                                showSnackbar(
                                    "خطأ", "لا يمكنك مراسلة هذا المستخدم");
                                print(widget.chat_stuta);
                              }
                            },
                          ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 5.h),
        ],
      ),
    );
  }
}
