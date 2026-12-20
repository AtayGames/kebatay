import 'package:flutter/material.dart';

/// Tiled zellige pattern background with a staggered "brick stacking" animation.
class ZelligeBackground extends StatefulWidget {
  final double tileSize;
  final Color? overlayColor;

  const ZelligeBackground({
    super.key,
    this.tileSize = 180,
    this.overlayColor = const Color(0x66000000),
  });

  @override
  State<ZelligeBackground> createState() => _ZelligeBackgroundState();
}

class _ZelligeBackgroundState extends State<ZelligeBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tile = widget.tileSize;
          final cols = (constraints.maxWidth / tile).ceil() + 1;
          final rows = (constraints.maxHeight / tile).ceil() + 1;
          final tiles = <Widget>[];
          final total = cols * rows;
          for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
              final index = r * cols + c;
              final start = (index / total) * 0.55;
              final end = (start + 0.45).clamp(0.0, 1.0);
              final anim = CurvedAnimation(
                parent: _controller,
                curve: Interval(start, end, curve: Curves.easeOutCubic),
              );
              tiles.add(
                Positioned(
                  left: c * tile,
                  top: r * tile,
                  width: tile,
                  height: tile,
                  child: FadeTransition(
                    opacity: anim,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.55, end: 1.0).animate(anim),
                      child: Image.asset(
                        'assets/images/backgrounds/zellige_pattern.png',
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.low,
                        errorBuilder: (context, error, stackTrace) =>
                            const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              );
            }
          }
          return ClipRect(
            child: Stack(
              children: [
                ...tiles,
                if (widget.overlayColor != null)
                  Positioned.fill(
                    child: ColoredBox(color: widget.overlayColor!),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
