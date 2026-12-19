import 'package:flame/components.dart';
import '../configuration/assets.dart';
import '../../services/asset_loader.dart';

class LanternComponent extends PositionComponent {
  LanternComponent({required Vector2 position, required double lanternHeight})
    : super(
        position: position,
        size: Vector2(lanternHeight * 0.55, lanternHeight),
        anchor: Anchor.bottomCenter,
        priority: 1,
      );

  @override
  Future<void> onLoad() async {
    final s = AssetLoader.sprite(Assets.lantern);
    if (s != null) add(SpriteComponent(sprite: s, size: size));
  }
}
