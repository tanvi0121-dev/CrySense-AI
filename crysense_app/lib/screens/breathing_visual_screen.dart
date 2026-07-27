import 'dart:async';
import 'package:flutter/material.dart';

class BreathingVisualScreen extends StatefulWidget {
  const BreathingVisualScreen({Key? key}) : super(key: key);

  @override
  State<BreathingVisualScreen> createState() => _BreathingVisualScreenState();
}

class _BreathingVisualScreenState extends State<BreathingVisualScreen> {
  Timer? _timer;
  bool isRunning = false;

  String phase = "Ready";
  double circleSize = 150;

  void _startBreathing() {
    isRunning = true;
    _runCycle();
    setState(() {});
  }

  void _stopBreathing() {
    _timer?.cancel();
    isRunning = false;
    phase = "Stopped";
    circleSize = 150;
    setState(() {});
  }

  void _runCycle() {
    if (!isRunning) return;

    phase = "Inhale";
    circleSize = 260;
    setState(() {});

    _timer = Timer(const Duration(seconds: 4), () {
      if (!isRunning) return;

      phase = "Hold";
      setState(() {});

      _timer = Timer(const Duration(seconds: 2), () {
        if (!isRunning) return;

        phase = "Exhale";
        circleSize = 150;
        setState(() {});

        _timer = Timer(const Duration(seconds: 6), _runCycle);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),

      // ✅ BACK BUTTON ADDED
      appBar: AppBar(
        backgroundColor: const Color(0xFF9B7EDE),
        elevation: 0,
        title: const Text("🌿 Breathing Exercise"),
        centerTitle: true,
      ),

      body: Column(
        children: [
          const SizedBox(height: 30),
          Expanded(
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(seconds: 4),
                curve: Curves.easeInOut,
                width: circleSize,
                height: circleSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [
                      Colors.white,
                      Color(0xFFE8DCFF),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withOpacity(0.3),
                      blurRadius: 50,
                      spreadRadius: 12,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  phase,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6A4BBC),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 30),
            child: ElevatedButton(
              onPressed: isRunning ? _stopBreathing : _startBreathing,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9B7EDE),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
              ),
              child: Text(
                isRunning ? "Stop Session" : "Start Breathing",
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
