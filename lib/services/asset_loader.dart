import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flutter/foundation.dart';
import '../game/configuration/assets.dart';

class AssetLoader {
  static final Set<String> _missing = <String>{};
  static final Set<String> _loaded = <String>{};

  static const imagePaths = [
    Assets.bgGame,
    Assets.bgMenu,
    Assets.bgGameOver,
    Assets.glass,
    Assets.table,
    Assets.teapot,
    Assets.glassEmpty,
    Assets.glassFilling,
    Assets.glassFull,
    Assets.glassOverflow,
    Assets.teaStream,
    Assets.mintLeaves,
    Assets.lantern,
    Assets.zellige,
    Assets.logo,
    Assets.playButton,
    Assets.settingsIcon,
    Assets.timerIcon,
    Assets.scoreIcon,
    Assets.splashParticles,
    Assets.perfectEffect,
  ];

  static Future<void> preload() async {
    for (final path in imagePaths) {
      try {
        await Flame.images.load(path);
        _loaded.add(path);
      } catch (e) {
        _missing.add(path);
        debugPrint('[AssetLoader] Missing image: $path ($e)');
      }
    }
    debugPrint(
      '[AssetLoader] loaded=${_loaded.length} missing=${_missing.length}',
    );
  }

  static bool has(String path) =>
      _loaded.contains(path) && !_missing.contains(path);

  static Sprite? sprite(String path) {
    if (!has(path)) return null;
    try {
      return Sprite(Flame.images.fromCache(path));
    } catch (e) {
      markMissing(path, e);
      return null;
    }
  }

  static Sprite? spriteFrame(
    String path, {
    required int columns,
    required int rows,
    required int index,
  }) {
    if (!has(path)) return null;
    try {
      final image = Flame.images.fromCache(path);
      final frameW = image.width / columns;
      final frameH = image.height / rows;
      final col = index % columns;
      final row = index ~/ columns;
      return Sprite(
        image,
        srcPosition: Vector2(col * frameW, row * frameH),
        srcSize: Vector2(frameW, frameH),
      );
    } catch (e) {
      markMissing(path, e);
      return null;
    }
  }

  static void markMissing(String path, Object error) {
    if (_missing.add(path)) {
      _loaded.remove(path);
      debugPrint('[AssetLoader] Missing asset: $path ($error)');
    }
  }

  static Set<String> get missing => Set.unmodifiable(_missing);
}
