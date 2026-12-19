import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../services/asset_loader.dart';
import '../services/audio_service.dart';
import '../services/score_storage.dart';
import 'components/game_background.dart';
import 'components/game_table.dart';
import 'components/tea_glass.dart';
import 'components/teapot.dart';
import 'components/tea_stream.dart';
import 'components/tea_particles.dart';
import 'components/lantern_component.dart';
import 'components/mint_decor.dart';
import 'components/perfect_effect.dart';
import 'configuration/assets.dart';
import 'configuration/game_config.dart';
import 'models/game_state.dart';
import 'models/glass_state.dart';
import 'systems/game_timer.dart';
import 'systems/pouring_system.dart';
import 'systems/scoring_system.dart';

class KebAtayGame extends FlameGame with DragCallbacks, TapCallbacks {
  final GameStateModel state = GameStateModel(
    glassCount: GameConfig.glassCount,
  );
  final ScoringSystem _scoring = ScoringSystem();
  late final PouringSystem _pouring = PouringSystem(_scoring);
  final GameTimerSystem _timer = GameTimerSystem();
  final ScoreStorage _storage = ScoreStorage();
  final AudioService audio = AudioService();

  late TeapotComponent teapot;
  late TeaStreamComponent stream;
  late TeaParticlesComponent particles;
  final List<TeaGlassComponent> glassComponents = [];

  bool _isPouring = false;
  int? _activeGlassIndex;
  bool _loadedBest = false;
  int _lastCountdownSecond = -1;

  @override
  Color backgroundColor() => const Color(0xFF1E3B31);

  @override
  Future<void> onLoad() async {
    await AssetLoader.preload();
    await audio.preload();
    camera.viewfinder.visibleGameSize = GameConfig.gameSize;
    camera.viewfinder.position = GameConfig.gameSize / 2;
    camera.viewfinder.anchor = Anchor.center;

    add(GameBackgroundComponent());
    add(GameTableComponent());
    add(LanternComponent(position: Vector2(70, 260), lanternHeight: 150));
    add(
      LanternComponent(
        position: Vector2(GameConfig.gameWidth - 70, 260),
        lanternHeight: 150,
      ),
    );
    add(MintDecorComponent(position: Vector2(170, 468), sizePx: 80));
    add(
      MintDecorComponent(
        position: Vector2(GameConfig.gameWidth - 170, 468),
        sizePx: 80,
      ),
    );

    final startX =
        (GameConfig.gameWidth -
            (GameConfig.glassCount - 1) * GameConfig.glassSpacing) /
        2;
    for (int i = 0; i < GameConfig.glassCount; i++) {
      final glass = TeaGlassComponent(
        state: state.glasses[i],
        position: Vector2(startX + i * GameConfig.glassSpacing, 500),
      );
      glassComponents.add(glass);
      add(glass);
    }

    teapot = TeapotComponent();
    stream = TeaStreamComponent();
    particles = TeaParticlesComponent();
    add(stream);
    add(particles);
    add(teapot);

    state.timeLeft = GameConfig.roundSeconds;
    state.phase = PlayPhase.ready;
    if (!_loadedBest) {
      state.bestScore = await _storage.loadBest();
      _loadedBest = true;
    }
  }

  void startRound() {
    state.reset(GameConfig.roundSeconds);
    state.phase = PlayPhase.playing;
    _isPouring = false;
    _activeGlassIndex = null;
    _lastCountdownSecond = -1;
    teapot.position = Vector2(GameConfig.gameWidth / 2, GameConfig.teapotY);
    teapot.setTilt(false);
    stream.active = false;
    overlays.remove('GameOver');
    overlays.remove('Pause');
    overlays.remove('HowToPlay');
    overlays.remove('Settings');
    audio.playSfx(Assets.sfxGameStart);
    audio.playMusic(Assets.musicGameplay);
  }

  void pauseGame() {
    if (state.phase == PlayPhase.playing) {
      state.phase = PlayPhase.paused;
      _isPouring = false;
      teapot.setTilt(false);
      audio.pauseMusic();
      overlays.add('Pause');
    }
  }

  void resumeGame() {
    if (state.phase == PlayPhase.paused) {
      state.phase = PlayPhase.playing;
      audio.resumeMusic();
      overlays.remove('Pause');
    }
  }

  void backToMenu() {
    state.phase = PlayPhase.ready;
    _isPouring = false;
    stream.active = false;
    teapot.setTilt(false);
    audio.stopMusic();
    overlays.remove('Pause');
    overlays.remove('GameOver');
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (state.phase == PlayPhase.playing) {
      _timer.update(state, dt);
      _handleCountdown();
      if (_isPouring) {
        _pourIntoTarget(dt);
      } else {
        stream.updateStream(
          from: teapot.spoutTip,
          to: teapot.spoutTip,
          active: false,
        );
        particles.setEmitting(false, teapot.spoutTip);
      }
      _checkEndConditions();
    } else {
      stream.updateStream(
        from: teapot.spoutTip,
        to: teapot.spoutTip,
        active: false,
      );
      particles.setEmitting(false, teapot.spoutTip);
    }
  }

  void _handleCountdown() {
    final sec = state.timeLeft.ceil();
    if (sec <= 10 && sec > 0 && sec != _lastCountdownSecond) {
      _lastCountdownSecond = sec;
      audio.playSfx(Assets.sfxCountdown, volume: 0.5);
    }
  }

  void _pourIntoTarget(double dt) {
    final target = _findTargetGlass();
    _activeGlassIndex = target?.index;
    if (target == null) {
      final miss = teapot.spoutTip + Vector2(0, 140);
      stream.updateStream(from: teapot.spoutTip, to: miss, active: true);
      particles.setEmitting(true, miss);
      return;
    }
    final targetPoint = Vector2(
      glassComponents[target.index].position.x,
      glassComponents[target.index].position.y - 80,
    );
    stream.updateStream(from: teapot.spoutTip, to: targetPoint, active: true);
    particles.setEmitting(true, targetPoint);
    final before = target.status;
    _pouring.pour(state, target, dt);
    if (before != target.status) {
      if (target.status == GlassStatus.overflow) {
        audio.playSfx(Assets.sfxOverflow);
        particles.burst(targetPoint, count: 10);
      } else if (target.status == GlassStatus.completed) {
        if (target.scoreAwarded >= 100) {
          audio.playSfx(Assets.sfxPerfect);
          add(PerfectEffectComponent(position: targetPoint + Vector2(0, -40)));
        } else {
          audio.playSfx(Assets.sfxGlassFill);
        }
        particles.burst(targetPoint, count: 8);
      }
    }
  }

  GlassState? _findTargetGlass() {
    final spoutX = teapot.spoutTip.x;
    GlassState? best;
    double bestDist = 99999;
    for (final g in state.glasses) {
      if (g.isDone) continue;
      final gx = glassComponents[g.index].position.x;
      final dist = (gx - spoutX).abs();
      if (dist < bestDist && dist < 75) {
        bestDist = dist;
        best = g;
      }
    }
    return best;
  }

  Future<void> _checkEndConditions() async {
    final allDone = state.glasses.every((g) => g.isDone);
    if (state.timeLeft <= 0 || allDone) {
      state.phase = PlayPhase.gameOver;
      _isPouring = false;
      teapot.setTilt(false);
      stream.active = false;
      for (final g in state.glasses) {
        if (g.status == GlassStatus.filling &&
            g.fill >= GameConfig.goodMin &&
            g.fill <= 1.0) {
          _pouring.finalizePour(state, g);
        }
      }
      if (state.score > state.bestScore) {
        state.bestScore = state.score;
        await _storage.saveBest(state.bestScore);
      }
      audio.stopMusic();
      audio.playSfx(Assets.sfxGameStart, volume: 0.4);
      audio.playMusic(Assets.musicGameOver);
      if (!overlays.isActive('GameOver')) overlays.add('GameOver');
    }
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    if (state.phase != PlayPhase.playing) return;
    _isPouring = true;
    teapot.setTilt(true);
    audio.playSfx(Assets.sfxPourStart, volume: 0.6);
    audio.playSfx(Assets.sfxPourLoop, volume: 0.25);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    if (state.phase != PlayPhase.playing) return;
    teapot.position.x = (teapot.position.x + event.localDelta.x).clamp(
      GameConfig.teapotMinX,
      GameConfig.teapotMaxX,
    );
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    _endPour();
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    _endPour();
  }

  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);
    if (state.phase != PlayPhase.playing) return;
    _isPouring = true;
    teapot.setTilt(true);
    audio.playSfx(Assets.sfxPourStart, volume: 0.6);
    audio.playSfx(Assets.sfxPourLoop, volume: 0.25);
  }

  @override
  void onTapUp(TapUpEvent event) {
    super.onTapUp(event);
    _endPour();
  }

  @override
  void onTapCancel(TapCancelEvent event) {
    super.onTapCancel(event);
    _endPour();
  }

  void _endPour() {
    if (!_isPouring) return;
    _isPouring = false;
    teapot.setTilt(false);
    audio.playSfx(Assets.sfxPourStop, volume: 0.5);
    final target = _activeGlassIndex != null
        ? state.glasses[_activeGlassIndex!]
        : _findTargetGlass();
    if (target != null &&
        !target.isDone &&
        target.fill >= GameConfig.goodMin &&
        target.fill <= 1.0) {
      final before = target.status;
      _pouring.finalizePour(state, target);
      if (target.status == GlassStatus.completed &&
          before != GlassStatus.completed) {
        if (target.scoreAwarded >= 100) {
          audio.playSfx(Assets.sfxPerfect);
          add(
            PerfectEffectComponent(
              position: Vector2(
                glassComponents[target.index].position.x,
                glassComponents[target.index].position.y - 130,
              ),
            ),
          );
        } else {
          audio.playSfx(Assets.sfxGlassFill);
        }
      }
      particles.burst(
        Vector2(
          glassComponents[target.index].position.x,
          glassComponents[target.index].position.y - 90,
        ),
        count: 8,
      );
    } else if (target != null &&
        !target.isDone &&
        target.fill > 0 &&
        target.fill < GameConfig.goodMin) {
      target.status = GlassStatus.filling;
    }
    _activeGlassIndex = null;
  }

  void onSettingsChanged() {
    audio.applySettings(sound: state.soundEnabled, music: state.musicEnabled);
    if (state.phase == PlayPhase.playing && state.musicEnabled) {
      audio.playMusic(Assets.musicGameplay);
    }
  }

  String rating() => _scoring.ratingFor(state);
}
