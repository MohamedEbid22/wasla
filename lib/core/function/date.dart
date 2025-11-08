import 'package:intl/intl.dart';

String formatMessageTime(String lastMessageTime) {
  DateTime? messageDate = tryParseDate(lastMessageTime);
  if (messageDate == null) return "";

  DateTime now = DateTime.now();
  DateTime today = DateTime(now.year, now.month, now.day);
  DateTime yesterday = today.subtract(Duration(days: 1));

  if (messageDate.isAfter(today)) {
    return DateFormat("HH:mm").format(messageDate);
  } else if (messageDate.isAfter(yesterday)) {
    return "أمس";
  } else {
    return DateFormat("dd/MM/yyyy").format(messageDate);
  }
}

DateTime? tryParseDate(String input) {
  List<String> formats = [
    "dd/MM/yyyy HH:mm",
    "yyyy-MM-ddTHH:mm:ss",
    "yyyy-MM-dd HH:mm:ss",
    "dd-MM-yyyy HH:mm",
    "MM/dd/yyyy HH:mm"
  ];

  for (var format in formats) {
    try {
      return DateFormat(format).parseStrict(input);
    } catch (_) {}
  }
  return null;
}
