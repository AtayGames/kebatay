import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../game/keb_atay_game.dart';
import '../ui/game_hud.dart';
import 'game_over_screen.dart';
import 'how_to_play_screen.dart';
import 'settings_screen.dart';

class GameScreen extends StatefulWidget {
  final int initialBest;
  const GameScreen({super.key, this.initialBest = 0});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final KebAtayGame _game;

  @override
  void initState() {
    super.initState();
    _game = KebAtayGame();
    _game.state.bestScore = widget.initialBest;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget(
        game: _game,
        initialActiveOverlays: const ['Hud'],
        overlayBuilderMap: {
          'Hud': (context, KebAtayGame game) => GameHud(game: game),
          'Pause': (context, KebAtayGame game) => _PauseOverlay(game: game),
          'GameOver': (context, KebAtayGame game) =>
              GameOverOverlay(game: game),
          'HowToPlay': (context, KebAtayGame game) => HowToPlayOverlay(
            onClose: () {
              game.overlays.remove('HowToPlay');
              game.resumeGame();
            },
          ),
          'Settings': (context, KebAtayGame game) => SettingsOverlay(
            game: game,
            onClose: () {
              game.overlays.remove('Settings');
            },
          ),
        },
      ),
    );
  }
}

class _PauseOverlay extends StatelessWidget {
  final KebAtayGame game;
  const _PauseOverlay({required this.game});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        width: 360,
        decoration: BoxDecoration(
          color: const Color(0xEE2A1B12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE6C36A), width: 3),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'PAUSED',
              style: TextStyle(
                color: Color(0xFFF6E7C8),
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _btn('Resume', () => game.resumeGame()),
            const SizedBox(height: 10),
            _btn('Restart', () {
              game.startRound();
            }),
            const SizedBox(height: 10),
            _btn('Settings', () {
              game.overlays.add('Settings');
            }),
            const SizedBox(height: 10),
            _btn('Main Menu', () {
              game.backToMenu();
              Navigator.of(context).popUntil((r) => r.isFirst);
            }),
          ],
        ),
      ),
    );
  }

  Widget _btn(String label, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1E6B5A),
          foregroundColor: const Color(0xFFF6E7C8),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        onPressed: onTap,
        child: Text(label, style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}
