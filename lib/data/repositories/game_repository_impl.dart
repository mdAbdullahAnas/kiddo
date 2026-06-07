import 'package:hive_flutter/hive_flutter.dart';
import '../../core/utils/question_generator.dart';
import '../../domain/entities/question.dart';
import '../../domain/entities/user_progress.dart';
import '../../domain/repositories/game_repository.dart';
import '../models/progress_model.dart';

class HiveGameRepository implements GameRepository {
  final Box<ProgressModel> _progressBox;
  final Box<int> _settingsBox;

  HiveGameRepository(this._progressBox, this._settingsBox);

  @override
  Future<List<Question>> getQuestions(ModuleType module, int level) async {
    return QuestionGenerator.generateQuestions(module, level);
  }

  @override
  Future<UserProgress> getProgress(ModuleType module) async {
    final model = _progressBox.get(module.name);
    if (model == null) {
      return UserProgress(module: module);
    }
    return model.toEntity();
  }

  @override
  Future<void> saveProgress(UserProgress progress) async {
    await _progressBox.put(
      progress.module.name,
      ProgressModel.fromEntity(progress),
    );
  }

  @override
  Future<int> getTotalXP() async {
    return _settingsBox.get('total_xp') ?? 0;
  }

  @override
  Future<void> updateXP(int increment) async {
    final current = await getTotalXP();
    await _settingsBox.put('total_xp', current + increment);
  }
}
