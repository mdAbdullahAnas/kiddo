import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/models/progress_model.dart';
import '../data/repositories/game_repository_impl.dart';
import '../domain/repositories/game_repository.dart';
import '../core/constants/app_constants.dart';

final progressBoxProvider = Provider<Box<ProgressModel>>((ref) {
  return Hive.box<ProgressModel>(AppConstants.userProgressBox);
});

final settingsBoxProvider = Provider<Box<int>>((ref) {
  return Hive.box<int>(AppConstants.settingsBox);
});

final gameRepositoryProvider = Provider<GameRepository>((ref) {
  final progressBox = ref.watch(progressBoxProvider);
  final settingsBox = ref.watch(settingsBoxProvider);
  return HiveGameRepository(progressBox, settingsBox);
});
