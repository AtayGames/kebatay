import 'package:flutter/material.dart';

class PixelButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color color;
  const PixelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = const Color(0xFF1E6B5A),
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: const Color(0xFFF6E7C8),
        side: const BorderSide(color: Color(0xFFE6C36A), width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: onPressed,
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}
