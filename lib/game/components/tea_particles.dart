import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/components.dart';
import '../configuration/game_config.dart';
import '../configuration/assets.dart';
import '../../services/asset_loader.dart';

class TeaParticle {
  Vector2 pos;
  Vector2 vel;
  double life;
  double maxLife;
  TeaParticle(this.pos, this.vel, this.life) : maxLife = life;
}

class TeaParticlesComponent extends Component {
  final math.Random _rng = math.Random();
  final List<TeaParticle> _particles = [];
  bool emitting = false;
  Vector2 origin = Vector2.zero();
  Sprite? _sprite;

  @override
  Future<void> onLoad() async {
    _sprite =
        AssetLoader.spriteFrame(
          Assets.splashParticles,
          columns: 3,
          rows: 1,
          index: 1,
        ) ??
        AssetLoader.sprite(Assets.splashParticles);
  }

  void burst(Vector2 at, {int count = 6}) {
    for (int i = 0; i < count; i++) {
      final v = Vector2(
        (_rng.nextDouble() - 0.5) * 90,
        -_rng.nextDouble() * 140 - 20,
      );
      _particles.add(TeaParticle(at.clone(), v, 0.4 + _rng.nextDouble() * 0.3));
    }
  }

  void setEmitting(bool value, Vector2 at) {
    emitting = value;
    origin = at;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (emitting && _rng.nextDouble() < 0.4) {
      burst(origin, count: 1);
    }
    for (final p in _particles) {
      p.life -= dt;
      p.vel.y += 260 * dt;
      p.pos += p.vel * dt;
    }
    _particles.removeWhere((p) => p.life <= 0);
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()..color = GameConfig.tea;
    for (final p in _particles) {
      final a = (p.life / p.maxLife).clamp(0.0, 1.0);
      paint.color = GameConfig.tea.withValues(alpha: a);
      if (_sprite != null) {
        _sprite!.render(
          canvas,
          position: p.pos - Vector2(4, 4),
          size: Vector2(8, 8),
          overridePaint: paint,
        );
      } else {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(p.pos.x, p.pos.y),
            width: 3,
            height: 3,
          ),
          paint,
        );
      }
    }
  }
}
