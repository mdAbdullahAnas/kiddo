import '../../domain/entities/question.dart';
import '../../domain/entities/user_progress.dart';

abstract class GameRepository {
  Future<List<Question>> getQuestions(ModuleType module, int level);
  Future<UserProgress> getProgress(ModuleType module);
  Future<void> saveProgress(UserProgress progress);
  Future<int> getTotalXP();
  Future<void> updateXP(int increment);
}
