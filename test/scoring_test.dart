import 'package:flutter_test/flutter_test.dart';
import 'package:keb_atay/game/models/glass_state.dart';
import 'package:keb_atay/game/systems/scoring_system.dart';
import 'package:keb_atay/game/systems/pouring_system.dart';
import 'package:keb_atay/game/models/game_state.dart';

void main() {
  group('ScoringSystem', () {
    final scoring = ScoringSystem();

    test('perfect range scores 100', () {
      final g = GlassState(index: 0, fill: 0.95);
      final delta = scoring.evaluateGlass(g);
      expect(delta, 100);
      expect(g.status, GlassStatus.completed);
    });

    test('overflow penalizes', () {
      final g = GlassState(index: 0, fill: 1.1);
      final delta = scoring.evaluateGlass(g);
      expect(delta, -25);
      expect(g.status, GlassStatus.overflow);
    });

    test('incomplete gives no score', () {
      final g = GlassState(index: 0, fill: 0.3);
      final delta = scoring.evaluateGlass(g);
      expect(delta, 0);
      expect(g.status, GlassStatus.filling);
    });
  });

  group('PouringSystem', () {
    test('pour fills and can overflow', () {
      final scoring = ScoringSystem();
      final pouring = PouringSystem(scoring);
      final state = GameStateModel(glassCount: 1)..phase = PlayPhase.playing;
      final glass = state.glasses.first;
      // pour for long enough to overflow
      for (int i = 0; i < 20; i++) {
        pouring.pour(state, glass, 0.2);
      }
      expect(glass.status, GlassStatus.overflow);
      expect(state.score, -25);
    });
  });
}
