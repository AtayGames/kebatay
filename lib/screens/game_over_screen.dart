import 'package:flutter/material.dart';
import '../game/keb_atay_game.dart';
import '../game/configuration/assets.dart';

class GameOverOverlay extends StatelessWidget {
  final KebAtayGame game;
  const GameOverOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final s = game.state;
    return Stack(
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: 0.25,
            child: Image.asset(
              'assets/images/${Assets.bgGameOver}',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const SizedBox.shrink(),
            ),
          ),
        ),
        Center(
          child: Container(
            width: 420,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xF22A1B12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE6C36A), width: 3),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'TIME UP',
                  style: TextStyle(
                    color: Color(0xFFE6C36A),
                    fontSize: 18,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Game Over',
                  style: TextStyle(
                    color: Color(0xFFF6E7C8),
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _row('Final Score', '${s.score}'),
                _row('Best Score', '${s.bestScore}'),
                _row('Completed', '${s.completedCount}/5'),
                _row('Perfect', '${s.perfectCount}'),
                _row('Overflowed', '${s.overflowCount}'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E6B5A),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    game.rating(),
                    style: const TextStyle(
                      color: Color(0xFFF6E7C8),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _btn(
                        'Play Again',
                        () => game.startRound(),
                        primary: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _btn('Main Menu', () {
                        game.backToMenu();
                        Navigator.of(context).popUntil((r) => r.isFirst);
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFFD8C9A8), fontSize: 16),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFF6E7C8),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _btn(String label, VoidCallback onTap, {bool primary = false}) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary
            ? const Color(0xFF1E6B5A)
            : const Color(0xFF7A4A2E),
        foregroundColor: const Color(0xFFF6E7C8),
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: const BorderSide(color: Color(0xFFE6C36A)),
      ),
      onPressed: onTap,
      child: Text(label),
    );
  }
}
