import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../game/configuration/assets.dart';

/// Draws [child] inside a dynamic ornate panel frame.
///
/// The frame is built from separate pixel-art pieces:
/// four corners (231x208), four repeating edges (top/bottom 87x84,
/// left/right 84x132), a center fill tile (32x32) and a crest (340x108)
/// that sits above the top edge. All sizes below are in design pixels
/// and are scaled by [cornerSize] / 84, where 84 is the border thickness
/// at native size. Edges repeat ("round" tiling, like CSS) to fill any
/// width or height, so the border art is never stretched.
class PanelFrame extends StatefulWidget {
  final double maxWidth;
  final double aspectRatio;

  /// Border thickness in logical pixels at 1x. The whole frame scales with it.
  final double cornerSize;

  /// Extra space between the frame border and the content.
  final double innerPad;

  final Widget child;

  const PanelFrame({
    super.key,
    required this.maxWidth,
    required this.aspectRatio,
    required this.child,
    this.cornerSize = 36,
    this.innerPad = 10,
  });

  @override
  State<PanelFrame> createState() => _PanelFrameState();
}

// Design metrics, taken from the HTML demo (pieces at 1x).
const double _cornerW = 231;
const double _cornerH = 208;
const double _hTileW = 87;
const double _hTileH = 84;
const double _vTileW = 84;
const double _vTileH = 132;
const double _crestW = 340;
const double _crestH = 108;
const double _crestLift = 88;
const double _fillInset = 84;
const double _contentPad = 110;
const double _minW = _cornerW * 2 + _hTileW; // 549
const double _minH = _cornerH * 2 + _vTileH; // 548
const double _nativeBorder = 84;

const List<String> _partNames = [
  'center',
  'corner_tl',
  'corner_tr',
  'corner_bl',
  'corner_br',
  'edge_top',
  'edge_bottom',
  'edge_left',
  'edge_right',
  'crest',
];

final Map<String, ui.Image> _imageCache = {};

Future<ui.Image> _loadImage(String name) async {
  final cached = _imageCache[name];
  if (cached != null) return cached;
  final data = await rootBundle.load(
    'assets/images/${Assets.frameDir}$name.png',
  );
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  final frame = await codec.getNextFrame();
  final image = frame.image;
  _imageCache[name] = image;
  return image;
}

class _FrameImages {
  final ui.Image center;
  final ui.Image tl;
  final ui.Image tr;
  final ui.Image bl;
  final ui.Image br;
  final ui.Image top;
  final ui.Image bottom;
  final ui.Image left;
  final ui.Image right;
  final ui.Image crest;

  const _FrameImages({
    required this.center,
    required this.tl,
    required this.tr,
    required this.bl,
    required this.br,
    required this.top,
    required this.bottom,
    required this.left,
    required this.right,
    required this.crest,
  });
}

class _PanelFrameState extends State<PanelFrame> {
  _FrameImages? _images;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final results = await Future.wait(_partNames.map(_loadImage));
    if (!mounted) return;
    setState(() {
      _images = _FrameImages(
        center: results[0],
        tl: results[1],
        tr: results[2],
        bl: results[3],
        br: results[4],
        top: results[5],
        bottom: results[6],
        left: results[7],
        right: results[8],
        crest: results[9],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.cornerSize / _nativeBorder;
    final crestSpace = _crestLift * s;
    final contentPad = _contentPad * s + widget.innerPad;

    return LayoutBuilder(
      builder: (context, constraints) {
        var width = widget.maxWidth;
        if (constraints.maxWidth.isFinite) {
          width = math.min(width, constraints.maxWidth);
        }
        width = math.max(width, _minW * s);

        final minFrameH = math.max(_minH * s, width / widget.aspectRatio);
        final minContentH = math.max(0.0, minFrameH - 2 * contentPad);

        return Center(
          child: Padding(
            padding: EdgeInsets.only(top: crestSpace),
            child: SizedBox(
              width: width,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _FramePainter(images: _images, scale: s),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(contentPad),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: minContentH),
                      child: Center(child: widget.child),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FramePainter extends CustomPainter {
  final _FrameImages? images;
  final double scale;

  const _FramePainter({required this.images, required this.scale});

  void _draw(Canvas canvas, ui.Image image, Rect dst, Paint paint) {
    final src = Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );
    canvas.drawImageRect(image, src, dst, paint);
  }

  void _tileH(
    Canvas canvas,
    ui.Image image,
    double left,
    double right,
    double top,
    double height,
    Paint paint,
  ) {
    final avail = right - left;
    if (avail <= 0.01) return;
    final n = math.max(1, (avail / (_hTileW * scale)).round());
    final tileW = avail / n;
    for (var i = 0; i < n; i++) {
      _draw(
        canvas,
        image,
        Rect.fromLTWH(left + i * tileW, top, tileW, height),
        paint,
      );
    }
  }

  void _tileV(
    Canvas canvas,
    ui.Image image,
    double left,
    double width,
    double top,
    double bottom,
    Paint paint,
  ) {
    final avail = bottom - top;
    if (avail <= 0.01) return;
    final n = math.max(1, (avail / (_vTileH * scale)).round());
    final tileH = avail / n;
    for (var i = 0; i < n; i++) {
      _draw(
        canvas,
        image,
        Rect.fromLTWH(left, top + i * tileH, width, tileH),
        paint,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final imgs = images;
    if (imgs == null) return;

    final s = scale;
    final w = size.width;
    final h = size.height;
    final paint = Paint()..filterQuality = FilterQuality.none;

    // Center fill.
    final inset = _fillInset * s;
    _draw(
      canvas,
      imgs.center,
      Rect.fromLTRB(inset, inset, w - inset, h - inset),
      paint,
    );

    // Repeating edges between the corners.
    final cornerW = _cornerW * s;
    final cornerH = _cornerH * s;
    _tileH(canvas, imgs.top, cornerW, w - cornerW, 0, _hTileH * s, paint);
    _tileH(
      canvas,
      imgs.bottom,
      cornerW,
      w - cornerW,
      h - _hTileH * s,
      _hTileH * s,
      paint,
    );
    _tileV(canvas, imgs.left, 0, _vTileW * s, cornerH, h - cornerH, paint);
    _tileV(
      canvas,
      imgs.right,
      w - _vTileW * s,
      _vTileW * s,
      cornerH,
      h - cornerH,
      paint,
    );
    // Corners.
    _draw(canvas, imgs.tl, Rect.fromLTWH(0, 0, cornerW, cornerH), paint);
    _draw(
      canvas,
      imgs.tr,
      Rect.fromLTWH(w - cornerW, 0, cornerW, cornerH),
      paint,
    );
    _draw(
      canvas,
      imgs.bl,
      Rect.fromLTWH(0, h - cornerH, cornerW, cornerH),
      paint,
    );
    _draw(
      canvas,
      imgs.br,
      Rect.fromLTWH(w - cornerW, h - cornerH, cornerW, cornerH),
      paint,
    );

    // Crest above the top edge, centered.
    _draw(
      canvas,
      imgs.crest,
      Rect.fromLTWH(
        (w - _crestW * s) / 2,
        -_crestLift * s,
        _crestW * s,
        _crestH * s,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) {
    return oldDelegate.images != images || oldDelegate.scale != scale;
  }
}
