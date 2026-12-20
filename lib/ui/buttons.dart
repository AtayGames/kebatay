import 'package:flutter/material.dart';
import '../game/configuration/assets.dart';
import 'pixel_text.dart';

class PixelButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final double width;
  final double height;
  const PixelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.width = 160,
    this.height = 64,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              'assets/images/${Assets.blankButton}',
              width: width,
              height: height,
              fit: BoxFit.fill,
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: width * 0.12),
              child: PixelText(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFFF6E7C8),
                  fontSize: height * 0.28,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
