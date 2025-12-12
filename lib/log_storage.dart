import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'log_model.dart';

class LogStorage {
  // Mendapatkan referensi file lokal untuk logs.json
  Future<File> get localFile async {
    final directory = await getApplicationDocumentsDirectory();
    final path = directory.path;
    return File('$path/device_logs.json');
  }

  // Mendapatkan direktori tempat foto disimpan secara permanen
  Future<Directory> get imageDirectory async {
    final directory = await getApplicationDocumentsDirectory();
    final imageDir = Directory('${directory.path}/log_images');
    if (!await imageDir.exists()) {
      await imageDir.create(recursive: true);
    }
    return imageDir;
  }

  // Menyalin file foto dari path sementara ke path permanen
  Future<String> saveImagePermanently(String temporaryPath) async {
    final imageDir = await imageDirectory;
    final fileName = 'log_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final permanentFile = File('${imageDir.path}/$fileName');

    // Melakukan penyalinan file
    await File(temporaryPath).copy(permanentFile.path);

    // Kembalikan path permanen yang baru
    return permanentFile.path;
  }

  // Memuat semua log dari file
  Future<List<LogEntry>> loadLogs() async {
    try {
      final file = await localFile;
      if (!await file.exists()) {
        return []; // Kembalikan list kosong jika file belum ada
      }

      final contents = await file.readAsString();
      final List<dynamic> jsonList = jsonDecode(contents);

      return jsonList.map((json) => LogEntry.fromJson(json)).toList();

    } catch (e) {
      print("Error memuat log: $e");
      return [];
    }
  }

  // Menyimpan list log ke file
  Future<File> saveLogs(List<LogEntry> logs) async {
    final jsonList = logs.map((log) => log.toJson()).toList();
    final String contents = jsonEncode(jsonList);
    final file = await localFile;

    return file.writeAsString(contents);
  }
}