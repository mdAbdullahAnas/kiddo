import 'module_type.dart';
export 'module_type.dart';

class UserProgress {
  final ModuleType module;
  final int currentLevel;
  final int totalXP;
  final Map<int, int> levelStars; // levelId -> stars (0-3)

  UserProgress({
    required this.module,
    this.currentLevel = 1,
    this.totalXP = 0,
    this.levelStars = const {},
  });

  bool isLevelUnlocked(int level) {
    // Beginner Level 1, Intermediate Level 1 (id 11), Advance Level 1 (id 41)
    if (level == 1 || level == 11 || level == 41) return true;
    return (levelStars[level - 1] ?? 0) == 3;
  }
}
