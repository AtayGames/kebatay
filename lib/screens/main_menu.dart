import 'package:flutter/material.dart';
import '../game/configuration/assets.dart';
import '../services/audio_service.dart';
import '../services/score_storage.dart';
import '../ui/image_button.dart';
import '../ui/pixel_digits.dart';
import 'game_screen.dart';
import 'how_to_play_screen.dart';
import 'settings_screen.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  final ScoreStorage _storage = ScoreStorage();
  int _best = 0;

  @override
  void initState() {
    super.initState();
    _load();
    AudioService.instance.playMusic(Assets.musicMenu);
  }

  Future<void> _load() async {
    final b = await _storage.loadBest();
    if (mounted) setState(() => _best = b);
  }

  void _openGame() async {
    AudioService.instance.playSfx(Assets.sfxButton);
    await AudioService.instance.stopMusic();
    if (!mounted) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => GameScreen(initialBest: _best)));
    _load();
    if (mounted) {
      AudioService.instance.playMusic(Assets.musicMenu);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/backgrounds/main_menu_background.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF2E5D4B), Color(0xFF1A332B)],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(child: Container(color: const Color(0x33000000))),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;

                final buttonWidth = (w * 0.20).clamp(180.0, 260.0);
                final buttonHeight = buttonWidth / 2;
                final buttonGap = (h * 0.025).clamp(8.0, 16.0);

                final badgeWidth = (w * 0.155).clamp(150.0, 200.0);
                final badgeHeight = badgeWidth * 576 / 1660;

                return Stack(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: w * 0.04),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: Center(
                              child: FractionallySizedBox(
                                heightFactor: 0.84,
                                child: Image.asset(
                                  'assets/images/${Assets.logo}',
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const SizedBox.shrink(),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: _buildButtons(
                              buttonWidth,
                              buttonHeight,
                              buttonGap,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: (h * 0.03).clamp(8.0, 16.0),
                      right: (w * 0.025).clamp(12.0, 24.0),
                      child: SizedBox(
                        width: badgeWidth,
                        height: badgeHeight,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.asset(
                              'assets/images/${Assets.scoreBadge}',
                              width: badgeWidth,
                              height: badgeHeight,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  const SizedBox.shrink(),
                            ),
                            Positioned(
                              left: badgeWidth * 0.47,
                              right: badgeWidth * 0.12,
                              top: 0,
                              bottom: 0,
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.center,
                                  child: PixelDigits(
                                    '$_best',
                                    height: badgeHeight * 0.46,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons(double width, double height, double gap) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ImageButton(
          asset: 'assets/images/${Assets.playButton}',
          semanticLabel: 'Play',
          width: width,
          height: height,
          onTap: _openGame,
        ),
        SizedBox(height: gap),
        ImageButton(
          asset: 'assets/images/${Assets.howToPlayButton}',
          semanticLabel: 'How to Play',
          width: width,
          height: height,
          onTap: () {
            AudioService.instance.playSfx(Assets.sfxButton);
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const HowToPlayScreen()));
          },
        ),
        SizedBox(height: gap),
        ImageButton(
          asset: 'assets/images/${Assets.settingsButton}',
          semanticLabel: 'Settings',
          width: width,
          height: height,
          onTap: () {
            AudioService.instance.playSfx(Assets.sfxButton);
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
          },
        ),
      ],
    );
  }
}
