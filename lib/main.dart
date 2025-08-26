import 'package:flutter/material.dart';
import 'screens/video_upload_screen.dart';

void main() {
  runApp(const OrrakApp());
}

class OrrakApp extends StatelessWidget {
  const OrrakApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Orrak Flutter Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const VideoUploadScreen(), // 앱 첫 화면
    );
  }
}
