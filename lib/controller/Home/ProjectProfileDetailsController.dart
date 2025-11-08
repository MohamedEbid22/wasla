import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ProjectProfileDetailsController extends GetxController {
  // قائمة ديناميكية للملفات الخاصة بالمشروع
  var projectFiles = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs; // مؤشر لتحميل البيانات
  String token = ''; // توكن المستخدم (يجب تهيئته)

  // استدعاء الـ API لجلب بيانات المشروع
  Future<void> fetchProjectFiles(String projectId) async {
    isLoading.value = true;
    try {
      final url =
          'https://wasla.icanforsoftware.com/api/project/$projectId/files';
      final response = await http.get(Uri.parse(url), headers: {
        'Authorization': 'Bearer $token',
      });

      if (response.statusCode == 200) {
        final data = response.body; // تعديل مناسب حسب صيغة البيانات
        projectFiles.value =
            (data as List).map((e) => e as Map<String, dynamic>).toList();
      } else {
        print('فشل جلب ملفات المشروع. الحالة: ${response.statusCode}');
      }
    } catch (e) {
      print('حدث خطأ أثناء جلب البيانات: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // حذف صورة معينة
  Future<void> deleteImage(String imageId) async {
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
        print('تم حذف الصورة');
        projectFiles.removeWhere((file) => file['id'].toString() == imageId);
      } else {
        print('فشل حذف الصورة. الحالة: ${response.statusCode}');
      }
    } catch (e) {
      print('حدث خطأ أثناء حذف الصورة: $e');
    }
  }
}
