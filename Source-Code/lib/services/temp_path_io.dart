import 'dart:io';

Future<String> buildRecordingPath(String fileName) async {
  final dir = Directory.systemTemp;
  return '${dir.path}${Platform.pathSeparator}$fileName';
}

Future<void> deleteRecordingFile(String path) async {
  try {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  } catch (_) {
    // Ignore file deletion errors safely.
  }
}
