import 'package:flutter/material.dart';
import '../game/keb_atay_game.dart';
import '../game/configuration/assets.dart';
import '../ui/image_button.dart';
import '../ui/panel_frame.dart';
import '../ui/pixel_digits.dart';
import '../ui/pixel_text.dart';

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
          child: PanelFrame(
            maxWidth: 420,
            aspectRatio: 4 / 3,
            cornerSize: 18,
            innerPad: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const PixelText(
                  'TIME UP',
                  style: TextStyle(
                    color: Color(0xFFE6C36A),
                    fontSize: 18,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 6),
                const PixelText(
                  'Game Over',
                  style: TextStyle(color: Color(0xFFF6E7C8), fontSize: 36),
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
                  child: PixelText(
                    game.rating(),
                    style: const TextStyle(
                      color: Color(0xFFF6E7C8),
                      fontSize: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ImageButton(
                      asset: 'assets/images/${Assets.startButton}',
                      semanticLabel: 'Play Again',
                      height: 64,
                      width: 128,
                      onTap: () => game.startRound(),
                    ),
                    const SizedBox(width: 16),
                    ImageButton(
                      asset: 'assets/images/${Assets.homeButton}',
                      semanticLabel: 'Main Menu',
                      height: 52,
                      width: 52,
                      onTap: () {
                        game.backToMenu();
                        Navigator.of(context).popUntil((r) => r.isFirst);
                      },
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
          PixelText(
            label,
            style: const TextStyle(color: Color(0xFFD8C9A8), fontSize: 16),
          ),
          PixelDigits(value, height: 20),
        ],
      ),
    );
  }
}
