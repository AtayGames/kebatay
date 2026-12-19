import 'package:flutter/material.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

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
              width: 640,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xCC2A1B12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE6C36A), width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'How to Play',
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
                  const SizedBox(height: 12),
                  _item(
                    Icons.touch_app,
                    'Drag the teapot left/right to position it above a glass.',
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
                    '90-100% = PERFECT (100)  •  75-89% = GREAT (70)  •  50-74% = GOOD (40)',
                  ),
                  _item(
                    Icons.warning_amber,
                    'Overflowing wastes tea and gives a penalty (-25).',
                  ),
                  _item(
                    Icons.timer,
                    'You have 60 seconds to serve all 5 glasses.',
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Tip: Release at the right moment for the perfect pour.',
                    style: TextStyle(
                      color: Color(0xFFE6C36A),
                      fontStyle: FontStyle.italic,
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

  Widget _item(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFE6C36A), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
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
    return Center(
      child: Container(
        width: 560,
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
              'How to Play',
              style: TextStyle(
                color: Color(0xFFF6E7C8),
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Drag to move the teapot. Hold and drag to pour. Fill glasses to the golden line. Avoid overflow. Serve 5 glasses in 60s.',
              style: TextStyle(color: Color(0xFFF6E7C8), fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onClose, child: const Text('Close')),
          ],
        ),
      ),
    );
  }
}
