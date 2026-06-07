import 'package:hive/hive.dart';
import '../../domain/entities/user_progress.dart';

part 'progress_model.g.dart';

@HiveType(typeId: 0)
class ProgressModel extends HiveObject {
  @HiveField(0)
  final String moduleName;
  
  @HiveField(1)
  final int currentLevel;
  
  @HiveField(2)
  final int totalXP;
  
  @HiveField(3)
  final Map<int, int> levelStars;

  ProgressModel({
    required this.moduleName,
    this.currentLevel = 1,
    this.totalXP = 0,
    this.levelStars = const {},
  });

  factory ProgressModel.fromEntity(UserProgress entity) {
    return ProgressModel(
      moduleName: entity.module.name,
      currentLevel: entity.currentLevel,
      totalXP: entity.totalXP,
      levelStars: entity.levelStars,
    );
  }

  UserProgress toEntity() {
    return UserProgress(
      module: ModuleType.values.firstWhere((e) => e.name == moduleName),
      currentLevel: currentLevel,
      totalXP: totalXP,
      levelStars: levelStars,
    );
  }
}
