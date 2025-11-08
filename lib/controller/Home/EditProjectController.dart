import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waslaa/controller/Home/ProfileOWNPageController.dart';
import 'package:waslaa/core/class/statusrequest.dart';

class EditProjectController extends GetxController {
  ProfileOwnPageController profileController =
      Get.put(ProfileOwnPageController());
  // Controllers
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final linkController = TextEditingController();

  // Reactive variables
  final selectedDate = Rxn<DateTime>();
  final mainImage = Rxn<File>();
  final additionalImages = <File>[].obs;
  var selectedSkillsIds = <int>[].obs; // قائمة ids للمهارات المختارة فقط
  var skills = <Map<String, dynamic>>[].obs; // قائمة المهارات (id و name)
  final Map<String, dynamic> project = Get.arguments;
  var Myskills = <Map<String, dynamic>>[].obs;
  var statusRequest = StatusRequest.none.obs; // حالة الطلب

  var specializationId = "".obs;
  var token = "".obs;

  // Initialize values from the project
  void initialize(Map<String, dynamic> project) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    specializationId.value = prefs.getString('specialization_id') ?? '';
    token.value = prefs.getString('token') ?? '';

    Myskills.assignAll(
        List<Map<String, dynamic>>.from(project['skills'].map((skill) => {
              'id': skill['id'],
              'name': skill['name'],
            })));
    selectedSkillsIds.value = Myskills.where((skill) => skill['id'] is int)
        .map<int>((skill) => skill['id'] as int)
        .toList();
    fetchSkills(specializationId.value);

    titleController.text = project['title'] ?? '';
    descriptionController.text = project['description'] ?? '';
    linkController.text = project['link'] ?? '';

    if (project['date_comletion'] != null) {
      selectedDate.value = DateTime.parse(project['date_comletion']);
    }

    // تحميل الصور الإضافية كروابط بدلاً من `File`
    List<String> additionalImageUrls =
        List<String>.from(project['files'].map((file) => file['url']));

    print("Title: ${project['title']}");
    print("Description: ${project['description']}");
    print("Main Image: ${project['main i_mage']}");
    print("Additional Images URLs: $additionalImageUrls"); // طباعة الروابط
    print("Date: ${project['date_comletion']}");
  }

  // Pick the main image
  Future<void> pickMainImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      mainImage.value = File(pickedFile.path);
    }
  }

  // Pick additional images
  Future<void> pickAdditionalImages() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage();
    if (pickedFiles != null) {
      additionalImages.addAll(pickedFiles.map((file) => File(file.path)));
    }
  }

  // Add skill
  void addSkill(int skillId) {
    if (!selectedSkillsIds.contains(skillId)) {
      selectedSkillsIds.add(skillId);
    }
  }

  // Remove skill
  void removeSkill(int skillId) {
    selectedSkillsIds.remove(skillId);
  }

  // Pick date
  Future<void> pickDate(BuildContext context) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate.value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      selectedDate.value = pickedDate;
    }
  }

  // Edit project and send data to API
  Future<void> editProject({
    required String projectId,
    required String title,
    required String description,
    required String dateComletion,
    required String link,
    required List<File> files,
    required List<int> skills,
    required String token,
  }) async {
    final url = Uri.parse(
        'https://wasla.icanforsoftware.com/api/edite/user/project?api_password=AHMED\$2024');

    try {
      statusRequest.value = StatusRequest.loading;

      // طباعة البيانات المدخلة للتأكد
      print('projectId: $projectId');
      print('title: $title');
      print('description: $description');
      print('date_comletion: $dateComletion');
      print('link: $link');
      print('skills: $skills');

      var request = http.MultipartRequest('POST', url)
        ..headers['Authorization'] = 'Bearer $token'
        ..fields['project_id'] = projectId
        ..fields['title'] = title
        ..fields['description'] = description
        ..fields['date_comletion'] = dateComletion
        ..fields['link'] = link;
      int index = 0;
      for (var skill in selectedSkillsIds) {
        request.fields['skills[$index]'] = skill.toString();
        index++;
      }

      // إذا كان المستخدم قد اختار صورة جديدة، أضفها إلى الطلب
      if (mainImage.value != null) {
        // إذا تم اختيار صورة جديدة، قم برفعها
        request.files.add(await http.MultipartFile.fromPath(
          'image',
          mainImage.value!.path,
        ));
      }

      // إضافة الصور الإضافية إذا كانت موجودة
      for (var file in files) {
        print('File: ${file.path}');
        var fileStream = http.ByteStream(file.openRead());
        var length = await file.length();
        var multipartFile = http.MultipartFile(
          'files[]', // التأكد من استخدام نفس الحقل كما في الـ API
          fileStream,
          length,
          filename: file.path.split('/').last,
        );
        request.files.add(multipartFile);
      }

      // إرسال الطلب
      var response = await request.send();

      // طباعة استجابة السيرفر
      var responseData = await response.stream.bytesToString();
      print('Response Data: $responseData');

      if (response.statusCode == 200) {
        var decodedData = json.decode(responseData);

        if (decodedData['message'] == "تم تعديل المشروع بنجاح") {
          Get.snackbar("نجاح", "تم تعديل المشروع بنجاح");

          await profileController.fetchUserProfile();
          initialize(project);

          statusRequest.value = StatusRequest.none;
        } else {
          statusRequest.value = StatusRequest.none;

          Get.snackbar(
              "خطأ", "فشل في تعديل المشروع: ${decodedData['message']}");
        }
      } else {
        statusRequest.value = StatusRequest.none;

        Get.snackbar("خطأ",
            "فشل في إرسال الطلب. رمز الحالة: ${response.statusCode}, التفاصيل: $responseData");
      }
    } catch (e) {
      statusRequest.value = StatusRequest.none;

      Get.snackbar("خطأ", "حدث خطأ أثناء الاتصال بالخادم: $e");
      print("Error: $e");
    }
  }

  // Save the project or updates
  Future<void> saveProject(String projectId) async {
    String formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate.value!);
    List<File> allFiles = [if (mainImage.value != null) mainImage.value!]
      ..addAll(additionalImages);

    await editProject(
      projectId: projectId,
      title: titleController.text,
      description: descriptionController.text,
      dateComletion: formattedDate,
      link: linkController.text,
      files: allFiles,
      skills: selectedSkillsIds,
      token: token.value,
    );
  }

  Future<void> deleteImage(String imageId, String token) async {
    final url =
        'https://wasla.icanforsoftware.com/api/delete/project/image/$imageId?api_password=AHMED\$2024';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 201) {
        print('Image deleted');
        await profileController.fetchUserProfile();
      } else {
        print('Failed to delete image. Status: ${response.statusCode}');
        print('Response: ${response.body}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  // Fetch skills based on specialization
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
          Get.snackbar("خطأ", "حدث خطأ أثناء جلب المهارات.");
        }
      } else {
        Get.snackbar("خطأ",
            "فشل في الاتصال بالخادم. رمز الحالة: ${response.statusCode}");
      }
    } catch (error) {
      Get.snackbar("خطأ", "حدث خطأ أثناء الاتصال بالخادم: $error");
    }
  }

  @override
  void onInit() async {
    super.onInit();
    initialize(project);
  }
}
