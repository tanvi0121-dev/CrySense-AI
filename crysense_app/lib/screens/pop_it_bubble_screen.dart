import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class PopItBubbleScreen extends StatefulWidget {
  const PopItBubbleScreen({Key? key}) : super(key: key);

  @override
  State<PopItBubbleScreen> createState() => _PopItBubbleScreenState();
}

class _PopItBubbleScreenState extends State<PopItBubbleScreen> {
  final int totalItems = 40;
  late List<bool> popped;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    popped = List.generate(totalItems, (_) => false);
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _pop(int index) async {
    if (popped[index]) return;

    setState(() {
      popped[index] = true;
    });

    // 🔊 Play pop sound
    await _audioPlayer.play(
      AssetSource('sounds/pop.mp3'),
    );

    // 🔄 Reset when all popped
    if (popped.every((e) => e)) {
      Future.delayed(const Duration(milliseconds: 600), _reset);
    }
  }

  void _reset() {
    setState(() {
      popped = List.generate(totalItems, (_) => false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text(
          "Pop & Relax",
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: totalItems,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
        ),
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => _pop(index),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: popped[index] ? 0.0 : 1.0,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color.fromARGB(255, 226, 150, 150)
                      .withOpacity(0.25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
