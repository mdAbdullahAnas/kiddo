import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'KiddoLearn';
  
  // Storage keys
  static const String userProgressBox = 'user_progress_box';
  static const String settingsBox = 'settings_box';

  // Game Settings
  static const int beginnerLevels = 10;
  static const int intermediateLevels = 30;
  static const int advanceLevels = 50;
  static const int totalLevels = beginnerLevels + intermediateLevels + advanceLevels;
  
  static const int xpPerCorrectAnswer = 10;
  static const int xpPerStar = 50;

  // Colors
  static const Color mathColor = Color(0xFF4A90E2);
  static const Color geometryColor = Color(0xFFF5A623);
  static const Color iqColor = Color(0xFF7ED321);
  static const Color puzzleColor = Color(0xFFBD10E0);
  static const Color matchingColor = Color(0xFF50E3C2);
  static const Color guessingColor = Color(0xFFD0021B);
}
