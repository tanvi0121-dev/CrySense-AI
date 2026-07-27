import 'package:flutter/material.dart';

import 'package:crysense_app/screens/pop_it_bubble_screen.dart';
import 'scribble_screen.dart';
import 'rain_sounds_screen.dart';
import 'breathing_visual_screen.dart';

class StressReliefScreen extends StatelessWidget {
  const StressReliefScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F2FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF9B7EDE),
        title: const Text("🧘 Stress Relief"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _SectionTitle("Quick Relax"),
          _SoftCard(
            icon: "🎈",
            title: "Bubble Pop",
            subtitle: "Pop bubbles to release stress",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PopItBubbleScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          const _SectionTitle("Creative Calm"),
          _SoftCard(
            icon: "✏️",
            title: "Scribble & Erase",
            subtitle: "Draw freely and clear your mind",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ScribbleEraseScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          const _SectionTitle("Breathing"),
          _SoftCard(
            icon: "🌿",
            title: "Breathing Visual",
            subtitle: "Calm breathing without sound",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const BreathingVisualScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          const _SectionTitle("Sleep & Calm"),
          _SoftCard(
            icon: "🌧",
            title: "Rain Sounds",
            subtitle: "Soothing sounds for deep calm",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RainSoundsScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/* ---------- SECTION TITLE ---------- */
class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF5B3FA6),
        ),
      ),
    );
  }
}

/* ---------- SOFT CARD ---------- */
class _SoftCard extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SoftCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4A2F8C),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: Colors.black38,
            ),
          ],
        ),
      ),
    );
  }
}
