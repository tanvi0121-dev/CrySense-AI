import 'dart:io';
import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import '../services/baby_service.dart';
import '../services/cry_service.dart';

class AudioScreen extends StatefulWidget {
  const AudioScreen({super.key});

  @override
  State<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends State<AudioScreen> {
  final AudioRecorder _recorder = AudioRecorder();

  Map<String, dynamic>? selectedBaby;

  bool isRecording = false;
  bool isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    _loadBaby();
  }

  Future<void> _loadBaby() async {
    final babies = await BabyService.getBabies();
    if (babies.isNotEmpty) {
      selectedBaby = babies.first;
    }
  }

  Future<void> _startRecording() async {
    if (selectedBaby == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No baby profile found")),
      );
      return;
    }

    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) return;

    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/cry_${DateTime.now().millisecondsSinceEpoch}.wav';

    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.wav),
      path: path,
    );

    setState(() => isRecording = true);
  }

  Future<void> _stopRecording() async {
    final path = await _recorder.stop();
    if (path == null) return;

    setState(() {
      isRecording = false;
      isAnalyzing = true;
    });

    final result = await CryService.analyzeAudio(
      babyId: selectedBaby!['_id'],
      filePath: path,
    );

    setState(() => isAnalyzing = false);

    if (result != null) {
      await CryService.createCry(
        babyId: selectedBaby!['_id'],
        cryType: result['emotion'],
      );

      _showSuggestionsDialog(result);
    }
  }

  // 🔥 PREMIUM SUGGESTION DIALOG
  void _showSuggestionsDialog(Map<String, dynamic> result) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(35),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFD7B6FF),
                  Color(0xFF7EB6FF),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                const Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 45,
                  color: Colors.white,
                ),

                const SizedBox(height: 15),

                Text(
                  "Detected: ${result['emotion']}",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "Confidence: ${result['confidence']}",
                  style: const TextStyle(
                    color: Colors.white70,
                  ),
                ),

                const SizedBox(height: 20),

                ...List.generate(
                  result['suggestions'].length,
                  (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      "• ${result['suggestions'][index]}",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF6D5BFF),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Close"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),
      appBar: AppBar(
        title: const Text("Audio Cry Detection"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Center(
        child: GestureDetector(
          onTap: () async {
            if (!isRecording) {
              await _startRecording();
            } else {
              await _stopRecording();
            }
          },
          child: Container(
            height: 180,
            width: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: isRecording
                    ? [Colors.redAccent, Colors.red]
                    : [Colors.deepPurple, Colors.purpleAccent],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.deepPurple.withOpacity(0.4),
                  blurRadius: 25,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: Center(
              child: Text(
                isAnalyzing
                    ? "Analyzing..."
                    : isRecording
                        ? "Listening..."
                        : "Tap to Record",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}