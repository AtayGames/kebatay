import 'package:flutter/material.dart';
import '../game/configuration/assets.dart';

/// Text widget for the custom font.
/// Digits are drawn with the digit images.
/// Characters the custom font does not have use a simple fallback font.
class PixelText extends StatelessWidget {
  static const String fontFamily = 'PixelgoldBevel';
  static const String fallbackFamily = 'monospace';

  /// The custom font glyphs look small at a given size. This factor makes
  /// them easy to read.
  static const double scale = 1.35;

  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow overflow;

  const PixelText(
    this.text, {
    super.key,
    this.style,
    this.textAlign = TextAlign.start,
    this.maxLines,
    this.overflow = TextOverflow.clip,
  });

  static bool isDigit(int c) => c >= 48 && c <= 57;

  /// True when the custom font has a glyph for this character.
  static bool isSupported(int c) {
    if (c == 32 || c == 0xA0) return true;
    if (c >= 65 && c <= 90) return true;
    if (c >= 97 && c <= 122) return true;
    return '!"\',.:;'.codeUnits.contains(c);
  }

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    final rawSize = base.fontSize ?? 14;
    final size = rawSize * scale;
    final color = base.color ?? const Color(0xFFF6E7C8);
    final spans = <InlineSpan>[];
    final buf = StringBuffer();
    var bufSupported = true;

    void flush() {
      if (buf.isEmpty) return;
      spans.add(
        TextSpan(
          text: buf.toString(),
          style: base.copyWith(
            fontFamily: bufSupported ? fontFamily : fallbackFamily,
            fontSize: size,
            color: color,
          ),
        ),
      );
      buf.clear();
    }

    for (final r in text.runes) {
      if (isDigit(r)) {
        flush();
        final d = String.fromCharCode(r);
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: rawSize * 0.05),
              child: Image.asset(
                'assets/images/${Assets.digit(d)}',
                height: rawSize * 1.3,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.none,
                errorBuilder: (context, error, stackTrace) => Text(
                  d,
                  style: base.copyWith(
                    fontFamily: fallbackFamily,
                    fontSize: size,
                    color: color,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        );
        continue;
      }
      final supported = isSupported(r);
      if (buf.isNotEmpty && supported != bufSupported) {
        flush();
      }
      bufSupported = supported;
      buf.writeCharCode(r);
    }
    flush();

    return RichText(
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      text: TextSpan(
        style: base.copyWith(
          fontFamily: fontFamily,
          fontFamilyFallback: const [fallbackFamily],
          fontSize: size,
          color: color,
        ),
        children: spans,
      ),
    );
  }
}
