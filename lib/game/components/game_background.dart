import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../configuration/game_config.dart';
import '../../services/asset_loader.dart';
import '../configuration/assets.dart';

class GameBackgroundComponent extends PositionComponent {
  GameBackgroundComponent() : super(size: GameConfig.gameSize, priority: -10);

  @override
  Future<void> onLoad() async {
    final sprite = AssetLoader.sprite(Assets.bgGame);
    if (sprite != null) {
      add(SpriteComponent(sprite: sprite, size: size, priority: -10));
    }
  }

  @override
  void render(Canvas canvas) {
    if (AssetLoader.has(Assets.bgGame)) return;
    final rect = size.toRect();
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [GameConfig.bgTop, GameConfig.bgBottom],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }
}
