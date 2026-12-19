enum GlassStatus { empty, filling, completed, overflow }

class GlassState {
  final int index;
  double fill; // 0.0..1.3
  GlassStatus status;
  int scoreAwarded;

  GlassState({
    required this.index,
    this.fill = 0,
    this.status = GlassStatus.empty,
    this.scoreAwarded = 0,
  });

  bool get isDone =>
      status == GlassStatus.completed || status == GlassStatus.overflow;

  void reset() {
    fill = 0;
    status = GlassStatus.empty;
    scoreAwarded = 0;
  }
}
