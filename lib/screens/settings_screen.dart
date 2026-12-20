import 'package:flutter/material.dart';
import '../game/keb_atay_game.dart';
import '../game/configuration/assets.dart';
import '../services/audio_service.dart';
import '../ui/image_button.dart';
import '../ui/panel_frame.dart';
import '../ui/zellige_background.dart';
import '../ui/pixel_text.dart';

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
      body: Stack(
        children: [
          const ZelligeBackground(
            tileSize: 190,
            overlayColor: Color(0x77000000),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: PanelFrame(
                  maxWidth: 560,
                  aspectRatio: 4 / 3,
                  cornerSize: 36,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: PixelText(
                              'Settings',
                              style: TextStyle(
                                color: Color(0xFFF6E7C8),
                                fontSize: 32,
                              ),
                            ),
                          ),
                          ImageButton(
                            asset: 'assets/images/${Assets.homeButton}',
                            semanticLabel: 'Back',
                            height: 44,
                            width: 44,
                            onTap: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _ToggleRow(
                        title: 'Sound Effects',
                        subtitle: 'Pour, splash, and score sounds',
                        value: _sound,
                        onChanged: (v) {
                          setState(() => _sound = v);
                          AudioService.instance.soundEnabled = v;
                        },
                      ),
                      _ToggleRow(
                        title: 'Music',
                        subtitle: 'Ambient Moroccan background music',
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
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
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
    return PanelFrame(
      maxWidth: 480,
      aspectRatio: 1248 / 832,
      cornerSize: 28,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PixelText(
            'Settings',
            style: TextStyle(color: Color(0xFFF6E7C8), fontSize: 28),
          ),
          const SizedBox(height: 12),
          _ToggleRow(
            title: 'Sound Effects',
            value: s.soundEnabled,
            onChanged: (v) {
              setState(() => s.soundEnabled = v);
              widget.game.onSettingsChanged();
            },
          ),
          _ToggleRow(
            title: 'Music',
            value: s.musicEnabled,
            onChanged: (v) {
              setState(() => s.musicEnabled = v);
              widget.game.onSettingsChanged();
            },
          ),
          const SizedBox(height: 8),
          Center(
            child: ImageButton(
              asset: 'assets/images/${Assets.homeButton}',
              semanticLabel: 'Close',
              height: 44,
              width: 44,
              onTap: widget.onClose,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PixelText(
                  title,
                  style: const TextStyle(
                    color: Color(0xFFF6E7C8),
                    fontSize: 16,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  PixelText(
                    subtitle!,
                    style: const TextStyle(
                      color: Color(0xFFCCBDA3),
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          ImageButton(
            asset: value
                ? 'assets/images/${Assets.toggleOn}'
                : 'assets/images/${Assets.toggleOff}',
            semanticLabel: title,
            width: 84,
            height: 62,
            onTap: () => onChanged(!value),
          ),
        ],
      ),
    );
  }
}
