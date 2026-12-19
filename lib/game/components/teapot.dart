import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/components.dart';
import '../configuration/game_config.dart';
import '../configuration/assets.dart';
import '../../services/asset_loader.dart';

class TeapotComponent extends PositionComponent {
  double tilt = 0;
  bool pouring = false;
  Sprite? _sprite;

  TeapotComponent()
    : super(
        position: Vector2(GameConfig.gameWidth / 2, GameConfig.teapotY),
        size: Vector2(GameConfig.teapotWidth, GameConfig.teapotHeight),
        anchor: Anchor.center,
        priority: 10,
      );

  @override
  Future<void> onLoad() async {
    _sprite = AssetLoader.sprite(Assets.teapot);
  }

  void setTilt(bool pouring) {
    this.pouring = pouring;
    tilt = pouring ? 0.35 : 0.0;
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    canvas.rotate(tilt);
    canvas.translate(-size.x / 2, -size.y / 2);

    if (_sprite != null) {
      _sprite!.render(canvas, size: size);
    } else {
      _drawFallback(canvas);
    }
    canvas.restore();
  }

  void _drawFallback(Canvas canvas) {
    final silver = Paint()..color = const Color(0xFFC9D1D6);
    final silverDark = Paint()..color = const Color(0xFF8E9AA3);
    final outline = Paint()
      ..color = const Color(0xFF5F6A73)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(35, 45, 100, 75),
      const Radius.circular(18),
    );
    canvas.drawRRect(body, silver);
    canvas.drawRRect(body, outline);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(65, 28, 40, 18),
        const Radius.circular(6),
      ),
      silverDark,
    );
    final spout = Path()
      ..moveTo(135, 60)
      ..lineTo(175, 78)
      ..lineTo(168, 90)
      ..lineTo(130, 78)
      ..close();
    canvas.drawPath(spout, silver);
    canvas.drawPath(spout, outline);
    final handle = Path()
      ..moveTo(40, 58)
      ..quadraticBezierTo(5, 82, 40, 108);
    canvas.drawPath(
      handle,
      Paint()
        ..color = const Color(0xFF7F8A93)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
  }

  Vector2 get spoutTip {
    final local = Vector2(size.x - 2, size.y * 0.58);
    final center = Vector2(size.x / 2, size.y / 2);
    final d = local - center;
    final cosA = math.cos(tilt);
    final sinA = math.sin(tilt);
    final rotated = Vector2(d.x * cosA - d.y * sinA, d.x * sinA + d.y * cosA);
    return position - (size / 2) + center + rotated;
  }
}
