import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waslaa/controller/Home/HomeController.dart';
import 'package:waslaa/controller/Home/NotificationsController.dart';

class ProfileOwnPageController extends GetxController {
  // Controllers for text fields
  late TextEditingController nameController;
  late TextEditingController countryController;
  late TextEditingController cityController;
  late TextEditingController phoneController;
  late TextEditingController addressController;
  late TextEditingController ageController;
  late TextEditingController specializationController;
  late TextEditingController jobTitleController;
  late TextEditingController introductionController;
  var specialties = <Map<String, dynamic>>[].obs; // List of specialties
  var selectedSpecialty = ''.obs; // Add this
  var searchTerm = ''.obs; // Add this
  var jobTitles = <Map<String, String>>[].obs; // قائمة المسميات الوظيفية
  var selectedJobTitle = ''.obs;
  var selectedSkillsIds = <int>[].obs; // قائمة ids للمهارات المختارة فقط

  // Reactive variables
  var profileImage = ''.obs; // Reactive variable for profile image
  var broker = 0.obs;
  var token = ''.obs;
  var userName = ''.obs;
  var userEmail = ''.obs;
  var userType = ''.obs; // Use string instead of int for userType
  var typeuser = 0.obs; // Reactive variable for user type
  var typeuserjop = 'لايوجد'.obs;
  var isLoading = false.obs; // Add loading state
  var ratingAverage = "0.0".obs;
  var fullStars = 0.obs;
  var halfStars = 0.obs;
  var emptyStars = 5.obs;

  // Additional data from API
  var country = ''.obs;
  var city = ''.obs;
  var phone = ''.obs;
  var address = ''.obs;
  var age = ''.obs;
  var gender = ''.obs;
  var introduction = ''.obs;
  var specialization = ''.obs;
  var jobTitle = ''.obs;
  var verification = 0.obs;
  var skills = <Map<String, dynamic>>[].obs; // قائمة المهارات (id و name)
  var projects = [].obs;
  var Myskills = <Map<String, dynamic>>[].obs;
  var identity_verification = 0.obs;
  var phone_verification = 0.obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize controllers with default values
    nameController = TextEditingController();
    countryController = TextEditingController();
    cityController = TextEditingController();
    phoneController = TextEditingController();
    addressController = TextEditingController();
    ageController = TextEditingController();
    specializationController = TextEditingController();
    jobTitleController = TextEditingController();
    introductionController = TextEditingController();
    Get.put(NotificationsController());
    getUserData(); // Fetch user data on initialization
  }

  Future<void> getUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token.value = prefs.getString('token') ?? '';
    userName.value = prefs.getString('userName') ?? '';
    userEmail.value = prefs.getString('userEmail') ?? '';
    userType.value = prefs.getString('usertype') ?? '';
    String category = "craftsman";

    // Update typeuser based on userType value
    if (userType.value == 'FREALANCER_USER' ||
        userType.value == 'CRAFTSMAN_USER') {
      typeuser.value = 2; // Freelancer or Craftsman
    } else if (userType.value == 'CLIENT_USER') {
      typeuser.value = 1; // Client
    } else {
      typeuser.value = 0; // Guest or other
    }

    if (userType.value == 'FREALANCER_USER') {
      category = "freelance";
    } else if (userType.value == 'CRAFTSMAN_USER') {
      category = "craftsman";
    } else {
      category = "client";
    }
    await fetchUserProfile();

    fetchSpecializations(category);
    print("object");

    // Fetch user profile data

    // تحقق من أن التخصص لا يكون فارغًا قبل استخدامه
    if (specialization.value.isNotEmpty) {
      var defaultSpecialty = specialties.firstWhere(
        (specialty) => specialty['name'] == specialization.value,
        orElse: () => {'name': 'اختر تخصصاً'}, // Default value if not found
      );
      selectedSpecialty.value = defaultSpecialty['name'];
    } else {
      selectedSpecialty.value =
          'اختر تخصصاً'; // أو قيمة افتراضية إذا لم يكن هناك تخصص
    }
  }

  Future<void> fetchSpecializations(String category) async {
    String apiUrl = 'https://wasla.icanforsoftware.com/api/get/specialization';

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        body: {
          'category': category,
          'api_password': 'AHMED\$2024',
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['message'] == 200) {
          specialties.value = responseData['data']
              .map<Map<String, dynamic>>((specialty) => {
                    'id': specialty['id'],
                    'name': specialty['name'],
                  })
              .toList();

          // تعيين التخصص الافتراضي إذا كان موجوداً
          var defaultSpecialty = specialties.firstWhere(
            (specialty) => specialty['name'] == specialization.value,
            orElse: () => {}, // Return an empty map instead of null
          );

          if (defaultSpecialty.isNotEmpty) {
            selectedSpecialty.value = defaultSpecialty['name'];
          }
          printSelectedSpecialtyId();
        } else {
          print("حدث خطأ، يرجى المحاولة لاحقًا.");
        }
      } else {
        print(response.statusCode);
      }
    } catch (error) {
      print(error);
    }
    var defaultSpecialty = specialties.firstWhere(
      (specialty) => specialty['name'] == specialization.value,
      orElse: () => {},
    );

    if (defaultSpecialty.isNotEmpty) {
      selectedSpecialty.value = defaultSpecialty['name'];
      // استدعاء fetchJobTitles بعد تعيين التخصص
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          'specialization_id', defaultSpecialty['id'].toString());
      await fetchJobTitles(defaultSpecialty['id'].toString());
      await fetchSkills(defaultSpecialty['id'].toString());
    }
  }

  Future<void> fetchJobTitles(String specializationId) async {
    String apiUrl =
        'https://wasla.icanforsoftware.com/api/job/titles/$specializationId?api_password=AHMED\$2024';

    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        if (responseData['message'] == 200) {
          jobTitles.value =
              responseData['data'].map<Map<String, String>>((job) {
            return {
              'id': job['id'].toString(),
              'name': job['name']?.toString() ?? '',
            };
          }).toList();
          var defaultSpecialty = jobTitles.firstWhere(
            (specialty) => specialty['name'] == jobTitle.value,
            orElse: () => {}, // Return an empty map instead of null
          );

          if (defaultSpecialty.isNotEmpty) {
            selectedJobTitle.value = defaultSpecialty['name']!;
          }
          print("Job titles fetched successfully");
        } else {
          print("Job");
        }
      } else {
        print("fetched ");
      }
    } catch (error) {
      print("error");
    }
  }

  void printSelectedSpecialtyId() {
    // التأكد من أن القيمة في specialization.value لا تحتوي على مسافات غير مرغوب فيها
    var selectedSpecialization = specialization.value.trim();

    // البحث عن التخصص المختار في قائمة التخصصات
    var defaultSpecialty = specialties.firstWhere(
      (specialty) => specialty['name']?.trim() == selectedSpecialization,
      orElse: () => {}, // إرجاع خريطة فارغة في حالة عدم العثور
    );

    if (defaultSpecialty.isNotEmpty) {
      print("${defaultSpecialty['id']}");
    } else {
      print("لم يتم العثور على التخصص المختار.");
    }
  }

  Future<void> fetchUserProfile() async {
    const String apiUrl =
        "https://wasla.icanforsoftware.com/api/user/profile?api_password=AHMED\$2024";

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          "Authorization": "Bearer ${token.value}",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['data'] != null) {
          var userData = data['data']['user'];
          var personalData = data['data']['personalData'];
          var ratingData = data['data']['rating'];

          // تأكد من أن القيم هي من النوع الصحيح
          userName.value = userData['name']?.toString() ?? '';
          userEmail.value = userData['email']?.toString() ?? '';
          typeuserjop.value = userData['type']?.toString() ?? '';
          broker.value = userData['broker'] ?? 0;
          country.value = personalData['country']?.toString() ?? '';
          city.value = personalData['city']?.toString() ?? '';
          identity_verification.value =
              personalData['identity_verification'] ?? 0;
          phone_verification.value = personalData['phone_verification'] ?? 0;
          phone.value = personalData['phone']?.toString() ?? '';
          address.value = personalData['address']?.toString() ?? '';
          age.value = personalData['age']?.toString() ?? '';
          gender.value = personalData['gender']?.toString() ?? '';
          introduction.value = personalData['interduction']?.toString() ?? '';
          specialization.value =
              personalData['specialization']?.toString() ?? '';
          jobTitle.value = personalData['jobTitle']?.toString() ?? '';
          profileImage.value = personalData['profile_image']?.toString() ?? '';
          verification.value = data['data']['verfication'] ?? 0;
          Myskills.assignAll(List<Map<String, dynamic>>.from(
              data['data']['skills'].map((skill) => {
                    'id': skill['id'],
                    'name': skill['name'],
                  })));
          selectedSkillsIds.value =
              Myskills.where((skill) => skill['id'] is int)
                  .map<int>((skill) => skill['id'] as int)
                  .toList();
          projects.assignAll(data['data']['projectsData']);

          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString('specialization',
              personalData['specialization']?.toString() ?? "");

          // تحديث بيانات التقييم
          ratingAverage.value = ratingData['average']?.toString() ?? '0.0';
          fullStars.value = ratingData['stars']['full'] ?? 0;
          halfStars.value = ratingData['stars']['half'] ?? 0;
          emptyStars.value = ratingData['stars']['empty'] ?? 5;

          print("==================77777777===============");
          print(personalData['profile_image']);
          print("==================7777777===============");

          // تحديث عناصر التحكم بالقيم الجديدة
          nameController.text = userName.value;
          countryController.text = country.value;
          cityController.text = city.value;
          phoneController.text = phone.value;
          addressController.text = address.value;
          ageController.text = age.value;
          specializationController.text = specialization.value;
          jobTitleController.text = jobTitle.value;
          introductionController.text = introduction.value;
        }
      } else {
        print(
            "فشل في جلب بيانات المستخدم: ${response.statusCode} - ${response.body}");
        handleErrorResponse(response);
      }
    } catch (e) {
      print("خطأ في جلب بيانات المستخدم: $e");
      String errorMessage = e.toString();
    }
  }

  Future<void> pickImage() async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final fileSize = await File(image.path).length();
      if (fileSize > 5120000) {
        Get.snackbar("Error", "يجب ألا يتجاوز حجم الملف 5120 كيلوبايت");
        return;
      }
      Get.snackbar(
        "",
        " ....جاري تغيير الصورة",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black,
        titleText: Text(
          "",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
            fontSize: 15.sp,
          ),
          textAlign: TextAlign.center,
        ),
        messageText: Text(
          " ....جاري تغيير الصورة",
          style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15.sp),
          textAlign: TextAlign.center,
        ),
      );

      try {
        var request = http.MultipartRequest(
          'POST',
          Uri.parse(
              'https://wasla.icanforsoftware.com/api/change/profile/image?api_password=AHMED\$2024'),
        );

        request.headers['Authorization'] = 'Bearer ${token.value}';
        request.files
            .add(await http.MultipartFile.fromPath('file', image.path));

        var response = await request.send();

        if (response.statusCode == 200) {
          var responseData = await response.stream.bytesToString();
          var data = json.decode(responseData);

          if (data['message'] == "تم تغيير الصورة الشخصية") {
            fetchUserProfile();
            Get.snackbar(
              "نجاح",
              "تم تغيير الصورة الشخصية بنجاح",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              titleText: Text(
                "نجاح",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 15.sp,
                ),
                textDirection: TextDirection.rtl,
              ),
              messageText: Text(
                "تم تغيير الصورة الشخصية بنجاح",
                style: TextStyle(color: Colors.white, fontSize: 13.sp),
                textDirection: TextDirection.rtl,
              ),
            );
            print("===========================================");
            print(profileImage.value);
            print("===========================================");
          } else {
            Get.snackbar(
              "خطأ",
              "فشل في تغيير الصورة",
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
                "فشل في تغيير الصورة",
                style: TextStyle(color: Colors.white, fontSize: 13.sp),
                textDirection: TextDirection.rtl,
              ),
            );
          }
        } else {
          handleImageUploadError(response as http.Response);
        }
      } catch (e) {
        Get.snackbar("خطأ", "خطأ أثناء تغيير الصورة: $e");
      }
    }
  }

  void handleErrorResponse(http.Response response) {
    String errorMessage = "خطأ غير معروف.";
    if (response.statusCode == 422) {
      errorMessage = "خطأ في التحقق: ${json.decode(response.body)['message']}";
    }
  }

  void handleImageUploadError(http.Response response) {
    String errorMessage = "خطأ غير معروف.";
    if (response.statusCode == 422) {
      errorMessage = "خطأ في التحقق: ${json.decode(response.body)['message']}";
    }
  }

  Future<void> fetchSkills(String specializationId) async {
    String apiUrl =
        'https://wasla.icanforsoftware.com/api/skills/profiles/$specializationId?api_password=AHMED\$2024';

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['message'] == "تم الحصول على المهارات بنجاح") {
          // تحديث قائمة المهارات
          skills.assignAll(List<Map<String, dynamic>>.from(
              responseData['data']['skills'].map((skill) => {
                    'id': skill['id'],
                    'name': skill['name'],
                  })));
        } else {
          print("حدث خطأ أثناء جلب المهارات.");
        }
      } else {
        print("فشل في الاتصال بالخادم. رمز الحالة: ${response.statusCode}");
      }
    } catch (error) {}
  }

  Future<void> updateUserProfile() async {
    const String apiUrl =
        "https://wasla.icanforsoftware.com/api/updateing/user/profile?api_password=AHMED\$2024";

    isLoading.value = true; // تشغيل اللودنج

    try {
      var request = http.MultipartRequest('POST', Uri.parse(apiUrl));
      request.headers['Authorization'] = 'Bearer ${token.value}';

      var specialization_id = specialties.firstWhere(
        (specialty) => specialty['name'] == selectedSpecialty.value,
        orElse: () => {'id': ''},
      )['id'];
      var jobTitleId = jobTitles.firstWhere(
        (job) => job['name'] == selectedJobTitle.value,
        orElse: () => {'id': ''},
      )['id'];

      String usergender = gender.value == "male" ? "1" : "0";

      // إعداد البيانات
      request.fields.addAll({
        'name': nameController.text,
        'country': countryController.text,
        'city': cityController.text,
        'phone': phoneController.text,
        'address': addressController.text,
        'age': ageController.text,
        'gender': usergender,
        'interduction': introductionController.text,
        'specialization_id': specialization_id.toString(),
        'job_title_id': jobTitleId.toString(),
      });

      // إضافة المهارات
      for (int i = 0; i < selectedSkillsIds.length; i++) {
        request.fields['skills[$i]'] = selectedSkillsIds[i].toString();
      }

      var response = await request.send();

      var responseData = await response.stream.bytesToString();
      var jsonResponse = json.decode(responseData);

      if (response.statusCode == 201) {
        await fetchUserProfile(); // تحديث البيانات بعد الحفظ
        Get.back(); // العودة إلى الصفحة السابقة
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('userName', userName.value);

        final controlleree = Get.put(HomeController());
        await controlleree.getUserData();

        Get.snackbar(
          "نجاح",
          jsonResponse['message'] ?? "تم تحديث الملف الشخصي بنجاح",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          titleText: Text(
            "نجاح",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 15.sp,
            ),
            textDirection: TextDirection.rtl,
          ),
          messageText: Text(
            jsonResponse['message'] ?? "تم تحديث الملف الشخصي بنجاح",
            style: TextStyle(color: Colors.white, fontSize: 13.sp),
            textDirection: TextDirection.rtl,
          ),
        );
      } else {
        String errorMsg =
            jsonResponse['message'] ?? "حدث خطأ أثناء تحديث البيانات.";
        if (jsonResponse.containsKey('errors')) {
          errorMsg += "\n" + jsonResponse['errors'].values.join("\n");
        }

        Get.snackbar(
          "خطأ",
          errorMsg,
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
            errorMsg,
            style: TextStyle(color: Colors.white, fontSize: 13.sp),
            textDirection: TextDirection.rtl,
          ),
        );
      }
    } catch (e) {
      Get.snackbar(
        "خطأ",
        "حدث خطأ أثناء تحديث البيانات: $e",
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
          "حدث خطأ أثناء تحديث البيانات: $e",
          style: TextStyle(color: Colors.white, fontSize: 13.sp),
          textDirection: TextDirection.rtl,
        ),
      );
    } finally {
      isLoading.value = false; // إيقاف اللودنج بعد انتهاء العملية
    }
  }

  Future<void> addBroker(String brokerCode) async {
    const String apiUrl =
        "https://wasla.icanforsoftware.com/api/add/broker?api_password=AHMED\$2024";

    if (token.value.isEmpty) {
      Get.snackbar(
        "خطأ",
        "يرجى تسجيل الدخول مرة أخرى.",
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
          "يرجى تسجيل الدخول مرة أخرى.",
          style: TextStyle(color: Colors.white, fontSize: 13.sp),
          textDirection: TextDirection.rtl,
        ),
      );
      return;
    }

    isLoading.value = true; // بدء التحميل

    try {
      final response = await http.post(
        Uri.parse("$apiUrl&broker_code=$brokerCode"),
        headers: {
          "Authorization": "Bearer ${token.value}",
          "Content-Type": "application/json",
        },
      );
      final data = json.decode(response.body);

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('brokerCode', brokerCode);

        Get.snackbar(
          "نجاح",
          data['message'] ?? "تم إضافة المتعهد بنجاح",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          titleText: Text(
            "نجاح",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 15.sp,
            ),
            textDirection: TextDirection.rtl,
          ),
          messageText: Text(
            data['message'] ?? "تم إضافة المتعهد بنجاح",
            style: TextStyle(color: Colors.white, fontSize: 13.sp),
            textDirection: TextDirection.rtl,
          ),
        );
        broker.value = 1; // تحديث حالة المتعهد
      } else {
        Get.snackbar(
          "خطأ",
          "فشل في إضافة المتعهد. رمز الحالة: ${data['message']}",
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
            "فشل في إضافة المتعهد: ${data['message']}",
            style: TextStyle(color: Colors.white, fontSize: 13.sp),
            textDirection: TextDirection.rtl,
          ),
        );
      }
    } catch (error) {
      Get.snackbar(
        "خطأ",
        "حدث خطأ أثناء إضافة المتعهد: $error",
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
          "حدث خطأ أثناء إضافة المتعهد: $error",
          style: TextStyle(color: Colors.white, fontSize: 13.sp),
          textDirection: TextDirection.rtl,
        ),
      );
    } finally {
      isLoading.value = false; // إنهاء التحميل
    }
  }

  @override
  void onClose() {
    // Dispose of controllers
    nameController.dispose();
    countryController.dispose();
    cityController.dispose();
    phoneController.dispose();
    addressController.dispose();
    ageController.dispose();
    specializationController.dispose();
    jobTitleController.dispose();
    super.onClose();
  }
}
