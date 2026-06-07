import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/kids_widgets.dart';
import '../../domain/entities/user_progress.dart';
import '../../services/service_locator.dart';

class GuessingLevelSelectionScreen extends ConsumerWidget {
  const GuessingLevelSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressFuture = ref.watch(gameRepositoryProvider).getProgress(ModuleType.guessing);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Guessing Levels'),
          backgroundColor: AppConstants.guessingColor,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Beginner'),
              Tab(text: 'Intermediate'),
              Tab(text: 'Advance'),
            ],
            indicatorColor: Colors.white,
            labelStyle: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: FutureBuilder<UserProgress>(
          future: progressFuture,
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            
            final progress = snapshot.data!;
            return TabBarView(
              children: [
                _buildLevelGrid(context, progress, 1, AppConstants.beginnerLevels, 0),
                _buildLevelGrid(context, progress, 1, AppConstants.intermediateLevels, AppConstants.beginnerLevels),
                _buildLevelGrid(context, progress, 1, AppConstants.advanceLevels, AppConstants.beginnerLevels + AppConstants.intermediateLevels),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildLevelGrid(BuildContext context, UserProgress progress, int start, int count, int offset) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: count,
      itemBuilder: (context, index) {
        final displayLevel = index + start;
        final globalLevel = displayLevel + offset;
        final isUnlocked = progress.isLevelUnlocked(globalLevel);
        final stars = progress.levelStars[globalLevel] ?? 0;

        return _LevelCard(
          level: displayLevel,
          stars: stars,
          isUnlocked: isUnlocked,
          onTap: () {
            if (isUnlocked) {
              context.push('/guessing-game/$globalLevel');
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Level Locked! Finish previous level first.')),
              );
            }
          },
        );
      },
    );
  }
}

class _LevelCard extends StatelessWidget {
  final int level;
  final int stars;
  final bool isUnlocked;
  final VoidCallback onTap;

  const _LevelCard({
    required this.level,
    required this.stars,
    required this.isUnlocked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return KidsCard(
      onTap: onTap,
      elevation: isUnlocked ? 4 : 1,
      color: isUnlocked ? Colors.white : Colors.grey[200],
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isUnlocked)
              const Icon(Icons.lock, size: 24, color: Colors.grey)
            else ...[
              Text(
                '$level',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (i) => Icon(
                    Icons.star,
                    size: 14,
                    color: i < stars ? Colors.amber : Colors.grey[300],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
