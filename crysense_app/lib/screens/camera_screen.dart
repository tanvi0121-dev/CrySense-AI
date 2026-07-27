import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/vision_service.dart';

class CameraScreen extends StatefulWidget {
  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {

  bool loading = false;

  Future recordVideo() async {
    final picker = ImagePicker();

    final pickedFile =
        await picker.pickVideo(source: ImageSource.camera);

    if (pickedFile != null) {
      File video = File(pickedFile.path);
      analyzeVideo(video);
    }
  }

  Future analyzeVideo(File video) async {

    setState(() {
      loading = true;
    });

    final result =
        await VisionService.uploadVideo(video);

    setState(() {
      loading = false;
    });

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Emotion Analysis"),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(result["summary"]),
              SizedBox(height: 10),
              ...result["suggestions"]
                  .map<Widget>((s) =>
                      Text("• $s"))
                  .toList(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Scan Baby Emotion"),
      ),
      body: Center(
        child: loading
            ? CircularProgressIndicator()
            : ElevatedButton(
                onPressed: recordVideo,
                child: Text("Record Video"),
              ),
      ),
    );
  }
}