import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class GameConfig {
  static const double gameWidth = 1280;
  static const double gameHeight = 720;

  static const double roundSeconds = 60;
  static const int glassCount = 5;
  static const double glassSpacing = 150;
  static const double glassWidth = 96;
  static const double glassHeight = 128;

  static const double teapotWidth = 180;
  static const double teapotHeight = 140;
  static const double teapotY = 210;
  static const double teapotMinX = 120;
  static const double teapotMaxX = 1160;
  static const double teapotMoveSpeed = 520; // px/sec for drag smoothing

  static const double pourRatePerSecond = 0.35; // normalized fill per sec
  static const double maxFill = 1.3; // >1.0 means overflow
  static const double idealMin = 0.90;
  static const double idealMax = 1.00;
  static const double greatMin = 0.75;
  static const double goodMin = 0.50;

  static const Color bgTop = Color(0xFF2E5D4B);
  static const Color bgBottom = Color(0xFF1E3B31);
  static const Color tableColor = Color(0xFF7A4A2E);
  static const Color tableTrim = Color(0xFFD8B26A);
  static const Color hudPanel = Color(0xAA2A1B12);
  static const Color gold = Color(0xFFE6C36A);
  static const Color tea = Color(0xFFC98B2A);
  static const Color mint = Color(0xFF4F8A4A);
  static const Color danger = Color(0xFFD9534F);
  static const Color cream = Color(0xFFF6E7C8);

  static Vector2 get gameSize => Vector2(gameWidth, gameHeight);
}
