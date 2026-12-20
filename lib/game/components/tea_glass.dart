import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../configuration/game_config.dart';
import '../configuration/assets.dart';
import '../models/glass_state.dart';
import '../../services/asset_loader.dart';
import '../../ui/pixel_text.dart';

class TeaGlassComponent extends PositionComponent {
  final GlassState state;
  Sprite? _empty;
  Sprite? _filling;
  Sprite? _full;
  Sprite? _overflow;

  TeaGlassComponent({required this.state, required Vector2 position})
    : super(
        position: position,
        size: Vector2(GameConfig.glassWidth, GameConfig.glassHeight),
        anchor: Anchor.bottomCenter,
        priority: 2,
      );

  @override
  Future<void> onLoad() async {
    _empty =
        AssetLoader.sprite(Assets.glassEmpty) ??
        AssetLoader.sprite(Assets.glass);
    _filling = AssetLoader.sprite(Assets.glassFilling) ?? _empty;
    _full = AssetLoader.sprite(Assets.glassFull) ?? _filling;
    _overflow =
        AssetLoader.spriteFrame(
          Assets.glassOverflow,
          columns: 3,
          rows: 1,
          index: 1,
        ) ??
        AssetLoader.sprite(Assets.glassOverflow) ??
        _full;
  }

  @override
  void render(Canvas canvas) {
    final hasArt = _empty != null;
    if (hasArt) {
      _renderArt(canvas);
    } else {
      _renderFallback(canvas);
    }

    if (state.status == GlassStatus.completed) {
      _drawTag(canvas, size.x, 'OK', const Color(0xFF5FAF5A));
    } else if (state.status == GlassStatus.overflow) {
      _drawTag(canvas, size.x, 'X', GameConfig.danger);
    }
  }

  void _renderArt(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    _empty!.render(canvas, size: size);

    final fill = state.fill.clamp(0.0, 1.0);
    if (state.status == GlassStatus.overflow) {
      _overflow?.render(canvas, size: size);
      _drawFillBar(canvas, w, h, fill);
      return;
    }

    if (fill > 0) {
      final sprite = (fill >= GameConfig.idealMin)
          ? (_full ?? _filling!)
          : (_filling ?? _full!);
      final src = sprite.src;
      final visibleFrac = fill.clamp(0.0, 1.0);
      final srcTop = src.bottom - src.height * visibleFrac;
      final dstTop = h - h * visibleFrac;
      final srcRect = Rect.fromLTRB(src.left, srcTop, src.right, src.bottom);
      final dstRect = Rect.fromLTRB(0, dstTop, w, h);
      canvas.save();
      canvas.clipRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.18, h * 0.08, w * 0.64, h * 0.8),
          const Radius.circular(8),
        ),
      );
      canvas.drawImageRect(sprite.image, srcRect, dstRect, Paint());
      canvas.restore();
    }

    _drawFillBar(canvas, w, h, fill);
  }

  void _drawFillBar(Canvas canvas, double w, double h, double fill) {
    final barX = w - 8;
    final barTop = h * 0.15;
    final barH = h * 0.7;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(barX, barTop, 5, barH),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0x66000000),
    );
    final idealY = barTop + barH * (1 - GameConfig.idealMax);
    canvas.drawRect(
      Rect.fromLTWH(
        barX,
        idealY,
        5,
        barH * (GameConfig.idealMax - GameConfig.idealMin),
      ),
      Paint()..color = const Color(0xAAE6C36A),
    );
    final fh = (barH * fill.clamp(0.0, 1.2)).clamp(0.0, barH);
    final color = fill > 1.0 ? GameConfig.danger : GameConfig.tea;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(barX, barTop + barH - fh, 5, fh),
        const Radius.circular(2),
      ),
      Paint()..color = color,
    );
  }

  void _renderFallback(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(10, 10, w - 20, h - 20),
      const Radius.circular(6),
    );
    final outline = Paint()
      ..color = const Color(0xFFE8F4F2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final glassFill = Paint()..color = const Color(0x334FC3C0);
    canvas.drawRRect(body, glassFill);
    canvas.drawRRect(body, outline);
    final idealTop = 10 + (h - 20) * (1 - GameConfig.idealMax);
    final idealBottom = 10 + (h - 20) * (1 - GameConfig.idealMin);
    canvas.drawRect(
      Rect.fromLTRB(12, idealTop, w - 12, idealBottom),
      Paint()..color = const Color(0x55E6C36A),
    );
    final clamped = state.fill.clamp(0.0, 1.0);
    if (clamped > 0) {
      final fillH = (h - 24) * clamped;
      final teaRect = Rect.fromLTWH(13, h - 12 - fillH, w - 26, fillH);
      final teaPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE3A84A), GameConfig.tea],
        ).createShader(teaRect);
      canvas.drawRect(teaRect, teaPaint);
    }
  }

  void _drawTag(Canvas canvas, double w, String t, Color color) {
    final r = RRect.fromRectAndRadius(
      Rect.fromLTWH(w / 2 - 12, -6, 24, 16),
      const Radius.circular(4),
    );
    canvas.drawRRect(r, Paint()..color = color);
    final tp = TextPainter(
      text: TextSpan(
        text: t,
        style: const TextStyle(
          color: Colors.white,
          fontFamily: PixelText.fontFamily,
          fontFamilyFallback: [PixelText.fallbackFamily],
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(w / 2 - tp.width / 2, -4));
  }
}
