import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class ScribbleEraseScreen extends StatefulWidget {
  const ScribbleEraseScreen({Key? key}) : super(key: key);

  @override
  State<ScribbleEraseScreen> createState() => _ScribbleEraseScreenState();
}

class _ScribbleEraseScreenState extends State<ScribbleEraseScreen> {
  final List<Offset?> _points = [];

  // 🎵 Separate players for clean control
  final AudioPlayer _drawPlayer = AudioPlayer();
  final AudioPlayer _erasePlayer = AudioPlayer();

  bool _isDrawing = false;

  @override
  void initState() {
    super.initState();
    _setupDrawPlayer();
  }

  Future<void> _setupDrawPlayer() async {
    await _drawPlayer.setReleaseMode(ReleaseMode.loop);
  }

  @override
  void dispose() {
    _drawPlayer.dispose();
    _erasePlayer.dispose();
    super.dispose();
  }

  // ▶️ Start looping draw sound
  Future<void> _startDrawingSound() async {
    if (_isDrawing) return;

    _isDrawing = true;

    await _drawPlayer.play(
      AssetSource('sounds/draw.mp3'),
      volume: 0.4,
    );
  }

  // ⏹ Stop draw sound
  Future<void> _stopDrawingSound() async {
    _isDrawing = false;
    await _drawPlayer.stop();
  }

  // 🧽 Erase sound
  Future<void> _playEraseSound() async {
    await _erasePlayer.play(
      AssetSource('sounds/erase.mp3'),
      volume: 0.6,
    );
  }

  void _clearCanvas() async {
    await _playEraseSound();
    setState(() {
      _points.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F2FF),
      appBar: AppBar(
        title: const Text("✏️ Scribble & Erase"),
        backgroundColor: const Color(0xFF9B7EDE),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _clearCanvas,
          ),
        ],
      ),
      body: GestureDetector(
        onPanStart: (details) async {
          await _startDrawingSound();

          RenderBox box = context.findRenderObject() as RenderBox;
          setState(() {
            _points.add(box.globalToLocal(details.globalPosition));
          });
        },
        onPanUpdate: (details) {
          RenderBox box = context.findRenderObject() as RenderBox;
          setState(() {
            _points.add(box.globalToLocal(details.globalPosition));
          });
        },
        onPanEnd: (_) async {
          await _stopDrawingSound();
          _points.add(null);
        },
        child: CustomPaint(
          painter: _ScribblePainter(_points),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _ScribblePainter extends CustomPainter {
  final List<Offset?> points;

  _ScribblePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF6A4BBC)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
