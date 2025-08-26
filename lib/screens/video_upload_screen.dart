import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:html' as html; // Web 전용
import '../services/api_service.dart';
import 'dart:io' show File;
import 'package:video_player/video_player.dart';
import 'package:flutter/widgets.dart';
import 'dart:ui' as ui;

class VideoUploadScreen extends StatefulWidget {
  const VideoUploadScreen({super.key});

  @override
  State<VideoUploadScreen> createState() => _VideoUploadScreenState();
}

class _VideoUploadScreenState extends State<VideoUploadScreen> {
  String? selectedFileName;
  bool isUploading = false;
  String? resultVideoPath;
  VideoPlayerController? _controller;
  html.VideoElement? _videoElement; // Web 전용

  Future<void> _pickFile() async {
    if (kIsWeb) {
      final uploadInput = html.FileUploadInputElement()..accept = 'video/*';
      uploadInput.click();

      uploadInput.onChange.listen((event) async {
        final file = uploadInput.files?.first;
        if (file != null) {
          setState(() {
            selectedFileName = file.name;
            isUploading = true;
            resultVideoPath = null;
          });

          try {
            await ApiService.uploadVideoWeb(file);

            if (!mounted) return;

            String mp4Name = selectedFileName!.split('.').first + ".mp4";
            resultVideoPath = "${ApiService.serverUrl}/results/result_$mp4Name";
            isUploading = false;

            _initializeVideoPlayerWeb(resultVideoPath!);
          } catch (e) {
            if (!mounted) return;
            setState(() => isUploading = false);
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text("❌ Web video upload failed: $e")));
          }
        }
      });
    } else {
      final videoFile = await ApiService.pickVideo();
      if (videoFile != null) {
        setState(() {
          selectedFileName = videoFile.path.split('/').last;
          isUploading = true;
          resultVideoPath = null;
        });

        try {
          await ApiService.uploadVideoMobile(videoFile);

          if (!mounted) return;

          String mp4Name = selectedFileName!.split('.').first + ".mp4";
          resultVideoPath = "${ApiService.serverUrl}/results/result_$mp4Name";
          isUploading = false;

          _initializeVideoPlayerMobile(resultVideoPath!);
        } catch (e) {
          if (!mounted) return;
          setState(() => isUploading = false);
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text("❌ Mobile video upload failed: $e")));
        }
      }
    }
  }

  void _initializeVideoPlayerWeb(String url) {
    _videoElement = html.VideoElement()
      ..src = url
      ..controls = true
      ..autoplay = true
      ..style.width = '100%'
      ..style.height = 'auto';

    // Flutter에서 Web용 video 요소를 보여주기 위해 HtmlElementView 사용
    // viewType 등록 필요
    // ignore: undefined_prefixed_name
    ui.platformViewRegistry.registerViewFactory('videoElement', (int viewId) => _videoElement!);

    setState(() {});
  }

  void _initializeVideoPlayerMobile(String url) {
    _controller = VideoPlayerController.networkUrl(Uri.parse(url))
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() {});
        _controller?.play();
      });
  }

  @override
  void dispose() {
    _controller?.dispose();
    _videoElement = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Video Upload & Analyze")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: isUploading ? null : _pickFile,
              child: const Text("🎥 Select Video"),
            ),
            if (selectedFileName != null) ...[
              const SizedBox(height: 20),
              Text("선택된 파일: $selectedFileName"),
            ],
            if (isUploading) ...[
              const SizedBox(height: 20),
              const CircularProgressIndicator(),
            ],
            if (kIsWeb && _videoElement != null) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: 600,
                height: 400,
                child: HtmlElementView(viewType: 'videoElement'),
              ),
            ],
            if (!kIsWeb && _controller != null && _controller!.value.isInitialized) ...[
              const SizedBox(height: 20),
              AspectRatio(
                aspectRatio: _controller!.value.aspectRatio,
                child: VideoPlayer(_controller!),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _controller!.value.isPlaying
                        ? _controller!.pause()
                        : _controller!.play();
                  });
                },
                child: Icon(
                  _controller!.value.isPlaying ? Icons.pause : Icons.play_arrow,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
