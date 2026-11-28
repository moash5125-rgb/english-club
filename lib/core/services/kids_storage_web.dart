import 'package:shared_preferences/shared_preferences.dart';

const String _webStorageKey = 'kids_progress_state_json_v1';

Future<String?> readKidsStateJson() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(_webStorageKey);
}

Future<void> writeKidsStateJson(String encodedJson) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_webStorageKey, encodedJson);
}
