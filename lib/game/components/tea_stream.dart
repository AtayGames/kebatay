import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/components.dart';
import '../configuration/game_config.dart';
import '../configuration/assets.dart';
import '../../services/asset_loader.dart';

class TeaStreamComponent extends PositionComponent {
  bool active = false;
  Vector2 from = Vector2.zero();
  Vector2 to = Vector2.zero();
  double _time = 0;
  Sprite? _sprite;

  TeaStreamComponent() : super(priority: 5);

  @override
  Future<void> onLoad() async {
    _sprite =
        AssetLoader.spriteFrame(
          Assets.teaStream,
          columns: 3,
          rows: 1,
          index: 1,
        ) ??
        AssetLoader.sprite(Assets.teaStream);
  }

  void updateStream({
    required Vector2 from,
    required Vector2 to,
    required bool active,
  }) {
    this.from = from;
    this.to = to;
    this.active = active;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (active) _time += dt;
  }

  @override
  void render(Canvas canvas) {
    if (!active) return;
    if (_sprite != null) {
      _renderSprite(canvas);
    } else {
      _renderFallback(canvas);
    }
  }

  void _renderSprite(Canvas canvas) {
    final dist = from.distanceTo(to);
    if (dist < 4) return;
    final angle = math.atan2(to.y - from.y, to.x - from.x) - math.pi / 2;
    final wobble = math.sin(_time * 18) * 2;
    canvas.save();
    canvas.translate(from.x + wobble, from.y);
    canvas.rotate(angle);
    // draw stretched sprite
    final w = 18.0;
    _sprite!.render(
      canvas,
      position: Vector2(-w / 2, 0),
      size: Vector2(w, dist),
    );
    canvas.restore();
    // splash dot
    canvas.drawCircle(
      Offset(to.x, to.y),
      4,
      Paint()..color = const Color(0xDDE8B86A),
    );
  }

  void _renderFallback(Canvas canvas) {
    final midX = (from.x + to.x) / 2 + math.sin(_time * 18) * 2;
    final path = Path()
      ..moveTo(from.x, from.y)
      ..quadraticBezierTo(midX, (from.y + to.y) / 2, to.x, to.y);
    final paint = Paint()
      ..color = GameConfig.tea
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, paint);
  }
}
