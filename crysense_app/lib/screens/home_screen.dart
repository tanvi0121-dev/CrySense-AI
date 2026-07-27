import 'package:flutter/material.dart';
import '../services/baby_service.dart';
import '../services/cry_service.dart';
import 'audio_screen.dart';
import 'video_camera_screen.dart';
import 'settings_screen.dart';
import 'create_baby_profile.dart';
import 'stress_relief_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> babies = [];
  Map<String, dynamic>? selectedBaby;

  bool isLoading = true;

  int totalCries = 0;
  String mostCommon = "unknown";
  String lastTime = "-";

  @override
  void initState() {
    super.initState();
    loadBabies();
  }

  Future<void> loadBabies() async {
    try {
      final data = await BabyService.getBabies();
      babies = List<Map<String, dynamic>>.from(data);

      if (babies.isEmpty) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const CreateBabyProfile()),
        );
        return;
      }

      selectedBaby = babies.first;
      await loadSummary();
    } catch (e) {
      debugPrint("Home error: $e");
    }

    if (mounted) setState(() => isLoading = false);
  }

  Future<void> loadSummary() async {
    try {
      final summary =
          await CryService.getTodaySummary(babyId: selectedBaby!['_id']);

      if (!mounted) return;

      setState(() {
        totalCries = summary['total_cries'] ?? 0;
        mostCommon = summary['most_common'] ?? "unknown";
        lastTime = summary['last_time'] ?? "-";
      });
    } catch (e) {
      debugPrint("Summary error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFEADCF8),
                    Color(0xFFD8EAF9),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),

                        /// HEADER
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Hello, ${selectedBaby?['name'] ?? ''}",
                              style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold),
                            ),
                            IconButton(
                              icon: const Icon(Icons.settings),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const SettingsScreen(),
                                  ),
                                );
                              },
                            )
                          ],
                        ),

                        const SizedBox(height: 50),

                        /// TWO CIRCLES
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceEvenly,
                          children: [
                            _circleButton(
                              icon: Icons.mic,
                              label: "Cry\nDetection",
                              colors: const [
                                Color(0xFF6D5BFF),
                                Color(0xFF5146D8),
                              ],
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const AudioScreen(),
                                  ),
                                ).then((_) => loadSummary());
                              },
                            ),
                            _circleButton(
                              icon: Icons.videocam_rounded,
                              label: "Face\nEmotion",
                              colors: const [
                                Color(0xFF8E2DE2),
                                Color(0xFF4A00E0),
                              ],
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const VideoCameraScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 60),

                        const Text(
                          "Today's Overview",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600),
                        ),

                        const SizedBox(height: 20),

                        Row(
                          children: [
                            Expanded(
                              child: _infoCard(
                                "$totalCries",
                                "Cries Today",
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _infoCard(
                                mostCommon,
                                "Top Reason",
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),

                        _infoCard(
                          lastTime,
                          "Last Recorded",
                          fullWidth: true,
                        ),

                        const SizedBox(height: 35),

                        /// CALM PARENT MODE
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const StressReliefScreen(),
                              ),
                            );
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                vertical: 22),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFB8E0B4),
                                  Color(0xFF9CD6A4),
                                ],
                              ),
                              borderRadius:
                                  BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.green
                                      .withOpacity(0.2),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.self_improvement,
                                      color: Colors.black87),
                                  SizedBox(width: 8),
                                  Text(
                                    "Calm Parent Mode",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight:
                                          FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required String label,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            height: 150,
            width: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: colors),
              boxShadow: [
                BoxShadow(
                  color: colors.last.withOpacity(0.35),
                  blurRadius: 30,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: Icon(icon,
                size: 45, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(String value, String label,
      {bool fullWidth = false}) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(label),
        ],
      ),
    );
  }
}