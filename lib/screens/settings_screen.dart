import 'package:flutter/material.dart';
import '../game/keb_atay_game.dart';
import '../game/configuration/assets.dart';
import '../services/audio_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _sound;
  late bool _music;

  @override
  void initState() {
    super.initState();
    _sound = AudioService.instance.soundEnabled;
    _music = AudioService.instance.musicEnabled;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2E5D4B), Color(0xFF1A332B)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Container(
              width: 480,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xCC2A1B12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE6C36A), width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Settings',
                          style: TextStyle(
                            color: Color(0xFFF6E7C8),
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: Color(0xFFF6E7C8)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    value: _sound,
                    onChanged: (v) {
                      setState(() => _sound = v);
                      AudioService.instance.soundEnabled = v;
                    },
                    activeThumbColor: const Color(0xFFE6C36A),
                    title: const Text(
                      'Sound Effects',
                      style: TextStyle(color: Color(0xFFF6E7C8)),
                    ),
                    subtitle: const Text(
                      'Pour, splash, and score sounds',
                      style: TextStyle(color: Color(0xFFCCBDA3)),
                    ),
                  ),
                  SwitchListTile(
                    value: _music,
                    onChanged: (v) {
                      setState(() => _music = v);
                      AudioService.instance.applySettings(
                        sound: _sound,
                        music: v,
                      );
                      if (v) {
                        AudioService.instance.playMusic(Assets.musicMenu);
                      }
                    },
                    activeThumbColor: const Color(0xFFE6C36A),
                    title: const Text(
                      'Music',
                      style: TextStyle(color: Color(0xFFF6E7C8)),
                    ),
                    subtitle: const Text(
                      'Ambient Moroccan background music',
                      style: TextStyle(color: Color(0xFFCCBDA3)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SettingsOverlay extends StatefulWidget {
  final KebAtayGame game;
  final VoidCallback onClose;
  const SettingsOverlay({super.key, required this.game, required this.onClose});

  @override
  State<SettingsOverlay> createState() => _SettingsOverlayState();
}

class _SettingsOverlayState extends State<SettingsOverlay> {
  @override
  Widget build(BuildContext context) {
    final s = widget.game.state;
    return Center(
      child: Container(
        width: 420,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xEE2A1B12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE6C36A), width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Settings',
              style: TextStyle(
                color: Color(0xFFF6E7C8),
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            SwitchListTile(
              value: s.soundEnabled,
              onChanged: (v) {
                setState(() => s.soundEnabled = v);
                widget.game.onSettingsChanged();
              },
              activeThumbColor: const Color(0xFFE6C36A),
              title: const Text(
                'Sound Effects',
                style: TextStyle(color: Color(0xFFF6E7C8)),
              ),
            ),
            SwitchListTile(
              value: s.musicEnabled,
              onChanged: (v) {
                setState(() => s.musicEnabled = v);
                widget.game.onSettingsChanged();
              },
              activeThumbColor: const Color(0xFFE6C36A),
              title: const Text(
                'Music',
                style: TextStyle(color: Color(0xFFF6E7C8)),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: widget.onClose,
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }
}
