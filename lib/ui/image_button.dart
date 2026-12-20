import 'package:flutter/material.dart';

/// A tappable PNG button. The image already contains the label and style.
class ImageButton extends StatefulWidget {
  final String asset;
  final VoidCallback onTap;
  final double? width;
  final double? height;
  final String semanticLabel;

  const ImageButton({
    super.key,
    required this.asset,
    required this.onTap,
    required this.semanticLabel,
    this.width,
    this.height,
  });

  @override
  State<ImageButton> createState() => _ImageButtonState();
}

class _ImageButtonState extends State<ImageButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.94 : 1.0,
          duration: const Duration(milliseconds: 90),
          child: Image.asset(
            widget.asset,
            width: widget.width,
            height: widget.height,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
