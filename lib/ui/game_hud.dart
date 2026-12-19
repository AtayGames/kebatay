import 'dart:async';
import 'package:flutter/material.dart';
import '../game/configuration/assets.dart';
import '../game/keb_atay_game.dart';
import '../game/models/game_state.dart';

class GameHud extends StatefulWidget {
  final KebAtayGame game;
  const GameHud({super.key, required this.game});

  @override
  State<GameHud> createState() => _GameHudState();
}

class _GameHudState extends State<GameHud> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.game.state;
    return SafeArea(
      child: Stack(
        children: [
          Positioned(
            left: 12,
            top: 8,
            right: 12,
            child: Row(
              children: [
                _panel(
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/images/${Assets.timerIcon}',
                        width: 20,
                        height: 20,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.timer,
                              color: Color(0xFFE6C36A),
                              size: 20,
                            ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _fmtTime(s.timeLeft),
                        style: TextStyle(
                          color: s.timeLeft <= 10
                              ? const Color(0xFFD9534F)
                              : const Color(0xFFF6E7C8),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                _panel(
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/images/${Assets.scoreIcon}',
                        width: 20,
                        height: 20,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.star,
                              color: Color(0xFFE6C36A),
                              size: 20,
                            ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${s.score}',
                        style: const TextStyle(
                          color: Color(0xFFF6E7C8),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                _panel(
                  child: Text(
                    'Glasses: ${s.completedCount}/5',
                    style: const TextStyle(
                      color: Color(0xFFF6E7C8),
                      fontSize: 16,
                    ),
                  ),
                ),
                const Spacer(),
                if (s.phase == PlayPhase.ready)
                  _actionBtn('START', () => widget.game.startRound())
                else if (s.phase == PlayPhase.playing)
                  _actionBtn('PAUSE', () => widget.game.pauseGame())
                else if (s.phase == PlayPhase.paused)
                  _actionBtn('RESUME', () => widget.game.resumeGame()),
                const SizedBox(width: 8),
                _iconBtn(Icons.home, () {
                  widget.game.backToMenu();
                  Navigator.of(context).popUntil((r) => r.isFirst);
                }),
              ],
            ),
          ),
          if (s.phase == PlayPhase.ready)
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Center(
                child: _panel(
                  child: const Text(
                    'Drag teapot to move  •  Hold & drag to pour tea',
                    style: TextStyle(color: Color(0xFFF6E7C8), fontSize: 16),
                  ),
                ),
              ),
            ),
          if (s.phase == PlayPhase.playing)
            Positioned(
              bottom: 14,
              left: 0,
              right: 0,
              child: Center(
                child: _panel(
                  child: Text(
                    _hintFor(s),
                    style: const TextStyle(
                      color: Color(0xFFE6C36A),
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String _hintFor(GameStateModel s) {
    final left = 5 - s.completedCount - s.overflowCount;
    return 'Target the golden line. Glasses left: ${left.clamp(0, 5)}';
  }

  static String _fmtTime(double t) {
    final s = t.ceil().clamp(0, 999);
    final m = (s ~/ 60).toString();
    final sec = (s % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }

  Widget _panel({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xAA2A1B12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF8B6A3E)),
      ),
      child: child,
    );
  }

  Widget _actionBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF1E6B5A),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE6C36A), width: 2),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFFF6E7C8),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xAA2A1B12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF8B6A3E)),
        ),
        child: Icon(icon, color: const Color(0xFFF6E7C8)),
      ),
    );
  }
}
