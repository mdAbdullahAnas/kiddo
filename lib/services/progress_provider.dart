import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entities/user_progress.dart';
import '../services/service_locator.dart';

/// Notifier for the total XP of the user.
class XPNotifier extends StateNotifier<AsyncValue<int>> {
  final Ref ref;
  XPNotifier(this.ref) : super(const AsyncValue.loading()) {
    loadXP();
  }

  Future<void> loadXP() async {
    state = const AsyncValue.loading();
    try {
      final xp = await ref.read(gameRepositoryProvider).getTotalXP();
      state = AsyncValue.data(xp);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateXP(int increment) async {
    try {
      await ref.read(gameRepositoryProvider).updateXP(increment);
      final current = state.value ?? 0;
      state = AsyncValue.data(current + increment);
    } catch (e) {
      // Handle error
    }
  }
}

final xpProvider = StateNotifierProvider<XPNotifier, AsyncValue<int>>((ref) => XPNotifier(ref));

/// Provider for user rank/level based on XP.
final userLevelProvider = Provider<int>((ref) {
  final xpAsync = ref.watch(xpProvider);
  return xpAsync.maybeWhen(
    data: (xp) => (xp / 500).floor() + 1, // Every 500 XP is a level
    orElse: () => 1,
  );
});

/// Provider for title based on level.
final userRankTitleProvider = Provider<String>((ref) {
  final level = ref.watch(userLevelProvider);
  if (level < 10) return 'Bot';
  if (level < 50) return 'Noob';
  if (level < 100) return 'Average';
  if (level < 200) return 'Pro';
  if (level < 275) return 'Legend';
  return 'Genius Kid';
});

/// Notifier for user progress in a specific module.
class ProgressNotifier extends StateNotifier<AsyncValue<UserProgress>> {
  final Ref ref;
  final ModuleType module;

  ProgressNotifier(this.ref, this.module) : super(const AsyncValue.loading()) {
    loadProgress();
  }

  Future<void> loadProgress() async {
    state = const AsyncValue.loading();
    try {
      final progress = await ref.read(gameRepositoryProvider).getProgress(module);
      state = AsyncValue.data(progress);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> saveProgress(UserProgress progress) async {
    try {
      await ref.read(gameRepositoryProvider).saveProgress(progress);
      state = AsyncValue.data(progress);
    } catch (e) {
      // Handle error
    }
  }
}

final progressProvider = StateNotifierProvider.family<ProgressNotifier, AsyncValue<UserProgress>, ModuleType>((ref, module) {
  return ProgressNotifier(ref, module);
});
