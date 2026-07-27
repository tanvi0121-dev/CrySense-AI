import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/vision_service.dart';
import '../services/baby_service.dart';

class VideoCameraScreen extends StatefulWidget {
  const VideoCameraScreen({super.key});

  @override
  State<VideoCameraScreen> createState() => _VideoCameraScreenState();
}

class _VideoCameraScreenState extends State<VideoCameraScreen> {
  bool isLoading = false;
  String? emotion;
  String? summary;
  String? lastTime;
  String? selectedBabyId;
  List<dynamic> suggestions = [];

  @override
  void initState() {
    super.initState();
    _loadLastEmotion();
    _loadBabyId();
  }

  // 🔹 Load last emotion from local storage
  Future<void> _loadLastEmotion() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      emotion = prefs.getString("last_emotion");
      summary = prefs.getString("last_summary");
      lastTime = prefs.getString("last_time");
    });
  }

  // 🔹 Load first baby automatically
  Future<void> _loadBabyId() async {
    try {
      final babies = await BabyService.getBabies();
      if (babies.isNotEmpty) {
        selectedBabyId = babies.first["_id"];
      }
    } catch (e) {
      print("Baby load error: $e");
    }
  }

  Future<void> recordAndAnalyze() async {
    if (selectedBabyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No baby profile found")),
      );
      return;
    }

    final picker = ImagePicker();

    final XFile? video = await picker.pickVideo(
      source: ImageSource.camera,
      maxDuration: const Duration(seconds: 10),
    );

    if (video == null) return;

    setState(() {
      isLoading = true;
      emotion = null;
      suggestions = [];
    });

    try {
      final result = await VisionService.analyzeVideo(
        File(video.path),
        selectedBabyId!,
      );

      emotion = result['dominant_emotion'];
      summary = result['summary'];
      suggestions = List.from(result['suggestions'] ?? []);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("last_emotion", emotion ?? "");
      await prefs.setString("last_summary", summary ?? "");
      await prefs.setString("last_time", DateTime.now().toString());

      lastTime = DateTime.now().toString();

      setState(() {});
    } catch (e) {
      print("Video error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  // 🎨 Emotion Colors
  List<Color> _getEmotionColors() {
    switch (emotion?.toLowerCase()) {
      case "happy":
        return const [Color(0xFF56CCF2), Color(0xFF2F80ED)];
      case "sad":
        return const [Color(0xFF4FACFE), Color(0xFF00F2FE)];
      case "angry":
        return const [Color(0xFFFF512F), Color(0xFFDD2476)];
      case "sleepy":
        return const [Color(0xFFB993D6), Color(0xFF8CA6DB)];
      case "surprise":
        return const [Color(0xFFFFB75E), Color(0xFFED8F03)];
      default:
        return const [Color(0xFF9C88FF), Color(0xFF6D5BFF)];
    }
  }

  String _getEmoji() {
    switch (emotion?.toLowerCase()) {
      case "happy":
        return "😊";
      case "sad":
        return "😢";
      case "angry":
        return "😡";
      case "sleepy":
        return "😴";
      case "surprise":
        return "😯";
      default:
        return "😐";
    }
  }

  String _formatTime(String time) {
    final dt = DateTime.parse(time);
    final diff = DateTime.now().difference(dt).inMinutes;
    return "$diff mins ago";
  }

  String _extractConfidence() {
    if (summary == null) return "";
    final match =
        RegExp(r"confidence\s+(\d+\.?\d*)").firstMatch(summary!);

    if (match != null) {
      return "Confidence: ${match.group(1)}";
    }
    return "";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F0FF),
      appBar: AppBar(
        title: const Text("Video Emotion Detection"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _recordButton(),
            const SizedBox(height: 40),
            if (isLoading) const CircularProgressIndicator(),
            if (emotion != null && !isLoading) ...[
              _emotionCard(),
              const SizedBox(height: 20),
              _videoInsightsCard(),
              const SizedBox(height: 20),
              _suggestionButton(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _recordButton() {
    return GestureDetector(
      onTap: recordAndAnalyze,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(
            colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
          ),
        ),
        child: const Center(
          child: Text(
            "🎥 Record Baby Video",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _emotionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(colors: _getEmotionColors()),
      ),
      child: Column(
        children: [
          const Text(
            "Detected Emotion",
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 10),
          Text(
            "${_getEmoji()} ${emotion ?? ""}",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            summary ?? "",
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _videoInsightsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Video Insights",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          Text(_extractConfidence()),
          const SizedBox(height: 6),
          if (lastTime != null)
            Text(
              "Last analyzed: ${_formatTime(lastTime!)}",
              style: const TextStyle(color: Colors.grey),
            ),
        ],
      ),
    );
  }

  Widget _suggestionButton() {
  return ElevatedButton(
    onPressed: () {
      _showSuggestions(context, List<String>.from(suggestions));
    },
    child: const Text("View Suggestions"),
  );
}

  void _showSuggestions(BuildContext context, List<String> suggestions) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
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

              const Text(
                "Suggestions",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 20),

              ...suggestions.map(
                (text) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    "• $text",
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
}