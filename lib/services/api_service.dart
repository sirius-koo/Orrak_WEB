import 'dart:html' as html;
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiService {
  static const String serverUrl = 'http://127.0.0.1:5000';

  // Flutter Web 전용 업로드
  static Future<void> uploadVideoWeb(html.File file) async {
    final reader = html.FileReader();
    reader.readAsArrayBuffer(file);
    await reader.onLoad.first;

    final request = html.HttpRequest();
    request.open('POST', '$serverUrl/analyze');
    request.setRequestHeader('Accept', 'application/json');

    final formData = html.FormData();
    formData.appendBlob('video', file, file.name);

    request.send(formData);
    await request.onLoad.first;

    if (request.status != 200) {
      throw Exception('Web video upload failed: ${request.responseText}');
    }
  }

  // Flutter 모바일용 업로드
  static Future<void> uploadVideoMobile(File file) async {
    final uri = Uri.parse('$serverUrl/analyze');
    final request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('video', file.path));
    final response = await request.send();

    if (response.statusCode != 200) {
      final respText = await response.stream.bytesToString();
      throw Exception('Mobile video upload failed: $respText');
    }
  }

  // 모바일 전용 파일 선택
  static Future<File?> pickVideo() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.video);
    if (result != null && result.files.single.path != null) {
      return File(result.files.single.path!);
    }
    return null;
  }
}
