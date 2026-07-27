import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class RainSoundsScreen extends StatefulWidget {
  const RainSoundsScreen({Key? key}) : super(key: key);

  @override
  State<RainSoundsScreen> createState() => _RainSoundsScreenState();
}

class _RainSoundsScreenState extends State<RainSoundsScreen> {
  final AudioPlayer _player = AudioPlayer();
  Timer? _sleepTimer;
  bool isPlaying = false;
  String currentSound = 'sounds/rain_light.mp3';

  @override
  void dispose() {
    _player.dispose();
    _sleepTimer?.cancel();
    super.dispose();
  }

  Future<void> _playSound(String sound) async {
    currentSound = sound;
    await _player.stop();
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.play(AssetSource(sound), volume: 0.35);
    setState(() => isPlaying = true);
  }

  void _togglePlay() async {
    if (isPlaying) {
      await _player.pause();
    } else {
      await _player.play(AssetSource(currentSound), volume: 0.35);
    }
    setState(() => isPlaying = !isPlaying);
  }

  void _startSleepTimer(int minutes) {
    _sleepTimer?.cancel();
    _sleepTimer = Timer(Duration(minutes: minutes), () async {
      await _player.stop();
      setState(() => isPlaying = false);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Sleep timer: $minutes minutes 🌙")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F4FF),

      // ✅ BACK BUTTON ADDED
      appBar: AppBar(
        backgroundColor: const Color(0xFF9B7EDE),
        elevation: 0,
        title: const Text("🌧 Rain Sounds"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const SizedBox(height: 30),
            GestureDetector(
              onTap: _togglePlay,
              child: CircleAvatar(
                radius: 45,
                backgroundColor: Colors.white,
                child: Icon(
                  isPlaying ? Icons.pause : Icons.play_arrow,
                  size: 40,
                  color: const Color(0xFF6A4BBC),
                ),
              ),
            ),
            const SizedBox(height: 40),
            _rainTile("🌧 Lighting rain sound ", 'sounds/rain_light.mp3'),
            _rainTile("⛈  Deep Rain Sound ", 'sounds/rain_deep.mp3'),
            _rainTile("🌿 Rain Wind Sound ", 'sounds/rain_wind.mp3'),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _timerButton(5),
                _timerButton(10),
                _timerButton(15),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _rainTile(String title, String sound) {
    return ListTile(
      title: Text(title),
      trailing: const Icon(Icons.play_arrow),
      onTap: () => _playSound(sound),
    );
  }

  Widget _timerButton(int minutes) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ElevatedButton(
        onPressed: () => _startSleepTimer(minutes),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
        ),
        child: Text("$minutes min",
            style: const TextStyle(color: Color(0xFF4A2F8C))),
      ),
    );
  }
}
