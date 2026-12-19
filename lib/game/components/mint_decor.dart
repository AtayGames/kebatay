import 'package:flame/components.dart';
import '../configuration/assets.dart';
import '../../services/asset_loader.dart';

class MintDecorComponent extends PositionComponent {
  final double sizePx;
  MintDecorComponent({required Vector2 position, required this.sizePx})
    : super(
        position: position,
        size: Vector2.all(sizePx),
        anchor: Anchor.center,
        priority: 1,
      );

  @override
  Future<void> onLoad() async {
    final s = AssetLoader.sprite(Assets.mintLeaves);
    if (s != null) add(SpriteComponent(sprite: s, size: size));
  }
}
