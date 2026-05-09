import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  // ── Constants ────────────────────────────────────────────────────────────────
  static const int gameDuration = 60;
  static const double dotSize = 56.0;

  // ── State ────────────────────────────────────────────────────────────────────
  int score = 0;
  int timeLeft = gameDuration;
  int? bestScore;
  bool isRunning = false;
  bool isFinished = false;
  bool dotFlash = false;

  double dotX = 100;
  double dotY = 100;

  Timer? _gameTimer;
  final Random _random = Random();

  // ── Game logic ───────────────────────────────────────────────────────────────
  void startGame() {
    setState(() {
      score = 0;
      timeLeft = gameDuration;
      isRunning = true;
      isFinished = false;
    });
    _placeDotRandom();
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        timeLeft--;
        if (timeLeft <= 0) _endGame();
      });
    });
  }

  void _endGame() {
    _gameTimer?.cancel();
    setState(() {
      isRunning = false;
      isFinished = true;
      if (bestScore == null || score > bestScore!) {
        bestScore = score;
      }
    });
  }

  void _onDotTapped() {
    if (!isRunning) return;
    setState(() {
      score++;
      dotFlash = true;
    });
    Future.delayed(const Duration(milliseconds: 80), () {
      if (mounted) {
        setState(() {
          dotFlash = false;
          _placeDotRandom();
        });
      }
    });
  }

  void _placeDotRandom(
      {double areaWidth = 300, double areaHeight = 380}) {
    final padding = dotSize + 8;
    dotX = padding + _random.nextDouble() * (areaWidth - padding * 2);
    dotY = padding + _random.nextDouble() * (areaHeight - padding * 2);
  }

  // ── Timer bar color ──────────────────────────────────────────────────────────
  Color get _timerColor {
    if (timeLeft <= 15) return const Color(0xFFE24B4A);
    if (timeLeft <= 30) return const Color(0xFFEF9F27);
    return const Color(0xFF378ADD);
  }

  // ── Result message ───────────────────────────────────────────────────────────
  String get _resultMessage {
    if (score >= 40) return '¡Reflejos de élite! 🏆';
    if (score >= 25) return '¡Muy bien! ¿Puedes superar tu récord?';
    return '¡Sigue practicando!';
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    super.dispose();
  }

  // ── UI ───────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // ── Title ───────────────────────────────────────────
              const Text(
                'Reaction Game',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Presiona el punto lo más rápido posible',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 20),

              // ── Stats row ───────────────────────────────────────
              Row(
                children: [
                  _statCard('Puntos', '$score'),
                  const SizedBox(width: 10),
                  _statCard('Tiempo', '${timeLeft}s'),
                  const SizedBox(width: 10),
                  _statCard('Mejor', bestScore != null ? '$bestScore' : '--'),
                ],
              ),
              const SizedBox(height: 12),

              // ── Timer bar ───────────────────────────────────────
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Container(
                  height: 6,
                  width: double.infinity,
                  color: Colors.grey.shade200,
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: timeLeft / gameDuration,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      color: _timerColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ── Game area ───────────────────────────────────────
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;

                    return Container(
                      width: w,
                      height: h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          children: [
                            // Idle / finished message
                            if (!isRunning)
                              Center(
                                child: isFinished
                                    ? _resultPanel()
                                    : _startPanel(),
                              ),

                            // Dot
                            if (isRunning)
                              Positioned(
                                left: dotX.clamp(
                                    0, w - dotSize),
                                top: dotY.clamp(
                                    0, h - dotSize),
                                child: GestureDetector(
                                  onTap: _onDotTapped,
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 80),
                                    width: dotSize,
                                    height: dotSize,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: dotFlash
                                          ? const Color(0xFF639922)
                                          : const Color(0xFF378ADD),
                                      boxShadow: [
                                        BoxShadow(
                                          color: (dotFlash
                                                  ? const Color(0xFF639922)
                                                  : const Color(0xFF378ADD))
                                              .withOpacity(0.35),
                                          blurRadius: 16,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                            // Place dot using area size
                            if (isRunning)
                              Builder(builder: (context) {
                                WidgetsBinding.instance
                                    .addPostFrameCallback((_) {
                                  if (dotX == 100 && dotY == 100) {
                                    setState(() => _placeDotRandom(
                                        areaWidth: w, areaHeight: h));
                                  }
                                });
                                return const SizedBox.shrink();
                              }),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Start panel ─────────────────────────────────────────────────────────────
  Widget _startPanel() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.ads_click, size: 48, color: Color(0xFF378ADD)),
        const SizedBox(height: 16),
        const Text(
          'Presiona Iniciar\npara jugar',
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
              height: 1.5),
        ),
        const SizedBox(height: 20),
        _primaryButton('Iniciar juego', startGame),
      ],
    );
  }

  // ── Result panel ─────────────────────────────────────────────────────────────
  Widget _resultPanel() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '¡Tiempo!',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: _timerColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$score puntos',
          style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1A1A2E)),
        ),
        const SizedBox(height: 6),
        Text(
          _resultMessage,
          style: const TextStyle(color: Colors.grey, fontSize: 14),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        _primaryButton('Jugar de nuevo', startGame),
      ],
    );
  }

  // ── Stat card ────────────────────────────────────────────────────────────────
  Widget _statCard(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Text(label,
                style: const TextStyle(
                    color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A2E))),
          ],
        ),
      ),
    );
  }

  // ── Primary button ───────────────────────────────────────────────────────────
  Widget _primaryButton(String label, VoidCallback onTap) {
    return SizedBox(
      width: 180,
      height: 48,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF378ADD),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: Text(
          label,
          style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15),
        ),
      ),
    );
  }
}
