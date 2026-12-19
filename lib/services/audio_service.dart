import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';
import '../game/configuration/assets.dart';

class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();
  factory AudioService() => instance;

  bool soundEnabled = true;
  bool musicEnabled = true;
  bool _musicStarted = false;
  String? _currentMusic;
  final Set<String> _missing = {};
  bool _preloaded = false;

  static const _all = [
    Assets.musicMenu,
    Assets.musicGameplay,
    Assets.musicGameOver,
    Assets.sfxPourLoop,
    Assets.sfxPourStart,
    Assets.sfxPourStop,
    Assets.sfxGlassFill,
    Assets.sfxPerfect,
    Assets.sfxOverflow,
    Assets.sfxButton,
    Assets.sfxCountdown,
    Assets.sfxGameStart,
  ];

  Future<void> preload() async {
    if (_preloaded) return;
    FlameAudio.audioCache.prefix = 'assets/audio/';
    for (final s in _all) {
      try {
        await FlameAudio.audioCache.load(s);
      } catch (e) {
        _missing.add(s);
        debugPrint('[AudioService] Missing audio: $s ($e)');
      }
    }
    _preloaded = true;
  }

  bool _has(String file) => !_missing.contains(file);

  void playSfx(String file, {double volume = 0.8}) {
    if (!soundEnabled || !_has(file)) return;
    try {
      FlameAudio.play(file, volume: volume);
    } catch (e) {
      debugPrint('[AudioService] sfx error $file: $e');
    }
  }

  Future<void> playMusic(String file, {double volume = 0.35}) async {
    if (!musicEnabled || !_has(file)) return;
    if (_currentMusic == file && _musicStarted) return;
    try {
      await FlameAudio.bgm.stop();
      await FlameAudio.bgm.play(file, volume: volume);
      _currentMusic = file;
      _musicStarted = true;
    } catch (e) {
      debugPrint('[AudioService] music error $file: $e');
    }
  }

  Future<void> stopMusic() async {
    try {
      await FlameAudio.bgm.stop();
      _musicStarted = false;
      _currentMusic = null;
    } catch (_) {}
  }

  Future<void> pauseMusic() async {
    try {
      await FlameAudio.bgm.pause();
    } catch (_) {}
  }

  Future<void> resumeMusic() async {
    if (!musicEnabled) return;
    try {
      await FlameAudio.bgm.resume();
    } catch (_) {}
  }

  void applySettings({required bool sound, required bool music}) {
    soundEnabled = sound;
    final wasMusic = musicEnabled;
    musicEnabled = music;
    if (wasMusic && !music) {
      stopMusic();
    }
  }
}
