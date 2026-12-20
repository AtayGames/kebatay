import 'package:flutter/material.dart';
import '../game/configuration/assets.dart';
import 'pixel_text.dart';

/// Renders text using the custom digit images (0-9).
/// Any non-digit character (like ":") is drawn as a plain text glyph.
class PixelDigits extends StatelessWidget {
  final String text;
  final double height;
  final Color fallbackColor;

  const PixelDigits(
    this.text, {
    super.key,
    this.height = 28,
    this.fallbackColor = const Color(0xFFF6E7C8),
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (final ch in text.split(''))
          if (_isDigit(ch))
            Padding(
              padding: EdgeInsets.symmetric(horizontal: height * 0.025),
              child: Image.asset(
                'assets/images/${Assets.digit(ch)}',
                height: height,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.none,
                errorBuilder: (context, error, stackTrace) => Text(
                  ch,
                  style: TextStyle(
                    color: fallbackColor,
                    fontFamily: PixelText.fontFamily,
                    fontFamilyFallback: const [PixelText.fallbackFamily],
                    fontSize: height,
                    fontWeight: FontWeight.bold,
                    height: 1,
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: EdgeInsets.symmetric(horizontal: height * 0.04),
              child: Text(
                ch,
                style: TextStyle(
                  color: fallbackColor,
                  fontFamily: PixelText.fontFamily,
                  fontFamilyFallback: const [PixelText.fallbackFamily],
                  fontSize: height * 1.05,
                  fontWeight: FontWeight.bold,
                  height: 1,
                ),
              ),
            ),
      ],
    );
  }

  static bool _isDigit(String ch) {
    final c = ch.codeUnitAt(0);
    return c >= 48 && c <= 57;
  }
}
