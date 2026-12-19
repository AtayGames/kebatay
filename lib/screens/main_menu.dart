import 'package:flutter/material.dart';
import '../game/configuration/assets.dart';
import '../services/audio_service.dart';
import '../services/score_storage.dart';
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
            child: Stack(
              children: [
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [_buildHero(), _buildButtons(context)],
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xAA2A1B12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE6C36A)),
                    ),
                    child: Text(
                      'Best: $_best',
                      style: const TextStyle(
                        color: Color(0xFFF6E7C8),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0x442A1B12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x66E6C36A), width: 2),
          ),
          child: Column(
            children: [
              Image.asset(
                'assets/images/ui/kebatay_logo.png',
                width: 220,
                height: 160,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
              const SizedBox(height: 8),
              const Text(
                'KebAtay',
                style: TextStyle(
                  color: Color(0xFFF6E7C8),
                  fontSize: 52,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  shadows: [
                    Shadow(
                      color: Color(0xFF000000),
                      offset: Offset(2, 2),
                      blurRadius: 0,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Moroccan Tea Pouring Challenge',
                style: TextStyle(
                  color: Color(0xFFE6C36A),
                  fontSize: 14,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildButtons(BuildContext context) {
    return SizedBox(
      width: 280,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MenuButton(
            label: 'PLAY',
            icon: Icons.play_arrow,
            assetIcon: Assets.playButton,
            primary: true,
            onTap: _openGame,
          ),
          const SizedBox(height: 14),
          _MenuButton(
            label: 'How to Play',
            icon: Icons.help_outline,
            onTap: () {
              AudioService.instance.playSfx(Assets.sfxButton);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HowToPlayScreen()),
              );
            },
          ),
          const SizedBox(height: 14),
          _MenuButton(
            label: 'Settings',
            icon: Icons.settings,
            assetIcon: Assets.settingsIcon,
            onTap: () {
              AudioService.instance.playSfx(Assets.sfxButton);
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
          const SizedBox(height: 24),
          const Text(
            'Pour with care. Serve with pride.',
            style: TextStyle(
              color: Color(0xFFF6E7C8),
              fontSize: 13,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final String? assetIcon;
  final VoidCallback onTap;
  final bool primary;
  const _MenuButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.assetIcon,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconSize = primary ? 28.0 : 22.0;
    final iconWidget = assetIcon == null
        ? Icon(icon, size: iconSize)
        : Image.asset(
            'assets/images/$assetIcon',
            width: iconSize,
            height: iconSize,
            errorBuilder: (context, error, stackTrace) =>
                Icon(icon, size: iconSize),
          );
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary
              ? const Color(0xFF1E6B5A)
              : const Color(0xFF7A4A2E),
          foregroundColor: const Color(0xFFF6E7C8),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          side: const BorderSide(color: Color(0xFFE6C36A), width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: onTap,
        icon: iconWidget,
        label: Text(
          label,
          style: TextStyle(
            fontSize: primary ? 24 : 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
