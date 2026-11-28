import 'dart:io';
import 'package:path_provider/path_provider.dart';

File? _cachedStateFile;

Future<File> _resolveFile() async {
  if (_cachedStateFile != null) return _cachedStateFile!;
  final docDir = await getApplicationDocumentsDirectory();
  _cachedStateFile = File('${docDir.path}/kids_progress_state.json');
  return _cachedStateFile!;
}

Future<String?> readKidsStateJson() async {
  final file = await _resolveFile();
  if (await file.exists()) {
    return file.readAsString();
  }
  return null;
}

Future<void> writeKidsStateJson(String encodedJson) async {
  final file = await _resolveFile();
  await file.writeAsString(encodedJson);
}
