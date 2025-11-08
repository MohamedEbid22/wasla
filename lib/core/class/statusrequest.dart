enum StatusRequest {
  none, // الحالة الافتراضية (لم يتم تنفيذ أي طلب)
  loading, // الطلب قيد التنفيذ
  success, // الطلب تم بنجاح
  failure, // فشل عام
  serverfailure, // فشل في الخادم
  offlinefailure, // انقطاع الاتصال بالإنترنت
  timeoutfailure, // فشل بسبب انتهاء الوقت
  unknownfailure // فشل غير معروف
}
