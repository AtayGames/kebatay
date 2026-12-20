import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../services/asset_loader.dart';
import '../../ui/pixel_text.dart';
import '../configuration/assets.dart';

class PerfectEffectComponent extends PositionComponent {
  PerfectEffectComponent({required Vector2 position})
    : super(
        position: position,
        size: Vector2(220, 90),
        anchor: Anchor.center,
        priority: 20,
      );

  double _t = 0;
  Sprite? _sprite;

  @override
  Future<void> onLoad() async {
    _sprite =
        AssetLoader.spriteFrame(
          Assets.perfectEffect,
          columns: 3,
          rows: 1,
          index: 1,
        ) ??
        AssetLoader.sprite(Assets.perfectEffect);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    position.y -= 20 * dt;
    if (_t > 0.9) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final a = (1.0 - (_t / 0.9)).clamp(0.0, 1.0);
    if (_sprite != null) {
      _sprite!.render(
        canvas,
        size: size,
        overridePaint: Paint()..color = Color.fromRGBO(255, 255, 255, a),
      );
    } else {
      final tp = TextPainter(
        text: TextSpan(
          text: 'Perfect!',
          style: TextStyle(
            color: Color.fromRGBO(246, 231, 200, a),
            fontFamily: PixelText.fontFamily,
            fontFamilyFallback: const [PixelText.fallbackFamily],
            fontSize: 38,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset((size.x - tp.width) / 2, (size.y - tp.height) / 2),
      );
    }
  }
}
