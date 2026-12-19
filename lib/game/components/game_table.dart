import 'dart:ui';
import 'package:flame/components.dart';
import '../configuration/game_config.dart';
import '../configuration/assets.dart';
import '../../services/asset_loader.dart';

class GameTableComponent extends PositionComponent {
  GameTableComponent()
    : super(
        position: Vector2(0, 430),
        size: Vector2(GameConfig.gameWidth, 290),
        priority: -1,
      );

  @override
  Future<void> onLoad() async {
    final sprite = AssetLoader.sprite(Assets.table);
    if (sprite != null) {
      add(SpriteComponent(sprite: sprite, size: size));
    }
  }

  @override
  void render(Canvas canvas) {
    if (AssetLoader.has(Assets.table)) return;
    final topRect = Rect.fromLTWH(0, 0, size.x, 70);
    canvas.drawRect(topRect, Paint()..color = GameConfig.tableTrim);
    final bodyRect = Rect.fromLTWH(0, 40, size.x, size.y - 40);
    canvas.drawRect(bodyRect, Paint()..color = GameConfig.tableColor);
  }
}
