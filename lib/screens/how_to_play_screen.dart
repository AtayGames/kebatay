import 'package:flutter/material.dart';
import '../game/configuration/assets.dart';
import '../ui/image_button.dart';
import '../ui/panel_frame.dart';
import '../ui/pixel_text.dart';
import '../ui/zellige_background.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A332B),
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
                  maxWidth: 760,
                  aspectRatio: 4 / 3,
                  cornerSize: 38,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          ImageButton(
                            asset: 'assets/images/${Assets.homeButton}',
                            semanticLabel: 'Back',
                            height: 44,
                            width: 44,
                            onTap: () => Navigator.pop(context),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: PixelText(
                              'How to Play',
                              style: TextStyle(
                                color: Color(0xFFF6E7C8),
                                fontSize: 30,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _item(
                        Icons.touch_app,
                        'Drag the teapot left or right to position it above a glass.',
                      ),
                      _item(
                        Icons.pan_tool,
                        'Press and hold while dragging to pour tea.',
                      ),
                      _item(
                        Icons.local_cafe,
                        'Fill each glass close to the golden ideal line.',
                      ),
                      _item(
                        Icons.star,
                        '90 to 100 percent: PERFECT, 100 points. 75 to 89 percent: GREAT, 70 points. 50 to 74 percent: GOOD, 40 points.',
                      ),
                      _item(
                        Icons.warning_amber,
                        'Overflow wastes tea and gives a penalty of 25 points.',
                      ),
                      _item(
                        Icons.timer,
                        'You have 60 seconds to serve all 5 glasses.',
                      ),
                      const SizedBox(height: 8),
                      const PixelText(
                        'Tip: Release at the right moment for the perfect pour.',
                        style: TextStyle(
                          color: Color(0xFFE6C36A),
                          fontSize: 15,
                          fontStyle: FontStyle.italic,
                        ),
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

  Widget _item(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFE6C36A), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: PixelText(
              text,
              style: const TextStyle(
                color: Color(0xFFF6E7C8),
                fontSize: 16,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HowToPlayOverlay extends StatelessWidget {
  final VoidCallback onClose;
  const HowToPlayOverlay({super.key, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const ZelligeBackground(tileSize: 190, overlayColor: Color(0x99000000)),
        PanelFrame(
          maxWidth: 600,
          aspectRatio: 2,
          cornerSize: 28,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ImageButton(
                    asset: 'assets/images/${Assets.homeButton}',
                    semanticLabel: 'Close',
                    height: 40,
                    width: 40,
                    onTap: onClose,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: PixelText(
                      'How to Play',
                      style: TextStyle(color: Color(0xFFF6E7C8), fontSize: 28),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const PixelText(
                'Drag to move the teapot. Hold and drag to pour. Fill glasses to the golden line. Avoid overflow. Serve 5 glasses in 60s.',
                style: TextStyle(color: Color(0xFFF6E7C8), fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
