import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../game/keb_atay_game.dart';
import '../game/configuration/assets.dart';
import '../ui/game_hud.dart';
import '../ui/image_button.dart';
import '../ui/panel_frame.dart';
import '../ui/pixel_text.dart';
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
      child: PanelFrame(
        maxWidth: 360,
        aspectRatio: 4 / 3,
        cornerSize: 18,
        innerPad: 16,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PixelText(
              'PAUSED',
              style: TextStyle(color: Color(0xFFF6E7C8), fontSize: 32),
            ),
            const SizedBox(height: 18),
            ImageButton(
              asset: 'assets/images/${Assets.startButton}',
              semanticLabel: 'Resume',
              height: 58,
              width: 116,
              onTap: () => game.resumeGame(),
            ),
            const SizedBox(height: 10),
            ImageButton(
              asset: 'assets/images/${Assets.playButton}',
              semanticLabel: 'Restart',
              height: 58,
              width: 116,
              onTap: () => game.startRound(),
            ),
            const SizedBox(height: 10),
            ImageButton(
              asset: 'assets/images/${Assets.settingsButton}',
              semanticLabel: 'Settings',
              height: 58,
              width: 116,
              onTap: () => game.overlays.add('Settings'),
            ),
            const SizedBox(height: 14),
            ImageButton(
              asset: 'assets/images/${Assets.homeButton}',
              semanticLabel: 'Main Menu',
              height: 46,
              width: 46,
              onTap: () {
                game.backToMenu();
                Navigator.of(context).popUntil((r) => r.isFirst);
              },
            ),
          ],
        ),
      ),
    );
  }
}
