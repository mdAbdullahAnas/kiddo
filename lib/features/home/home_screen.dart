import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/kids_widgets.dart';
import '../../services/service_locator.dart';
import '../../domain/entities/module_type.dart';
import '../../services/progress_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userLevel = ref.watch(userLevelProvider);
    final userRank = ref.watch(userRankTitleProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('KiddoLearn'),
        actions: [
          _buildXPBadge(ref),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.blueAccent.withOpacity(0.2),
                  child: Text(
                    '$userLevel',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back!',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      userRank,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.blueAccent,
                          ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Choose your adventure!',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 24),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                _ModuleCard(
                  module: ModuleType.math,
                  title: 'Math',
                  icon: Icons.add_circle,
                  color: AppConstants.mathColor,
                  onTap: () => context.push('/math-levels'),
                ),
                _ModuleCard(
                  module: ModuleType.geometry,
                  title: 'Geometry',
                  icon: Icons.category,
                  color: AppConstants.geometryColor,
                  onTap: () => context.push('/geometry-levels'),
                ),
                _ModuleCard(
                  module: ModuleType.iq,
                  title: 'Sequences',
                  icon: Icons.psychology,
                  color: AppConstants.iqColor,
                  onTap: () => context.push('/iq-levels'),
                ),
                _ModuleCard(
                  module: ModuleType.puzzle,
                  title: 'Puzzle',
                  icon: Icons.extension,
                  color: AppConstants.puzzleColor,
                  onTap: () => context.push('/puzzle-levels'),
                ),
                _ModuleCard(
                  module: ModuleType.matching,
                  title: 'Matching',
                  icon: Icons.link,
                  color: AppConstants.matchingColor,
                  onTap: () => context.push('/matching-levels'),
                ),
                _ModuleCard(
                  module: ModuleType.guessing,
                  title: 'Guessing',
                  icon: Icons.help_outline,
                  color: AppConstants.guessingColor,
                  onTap: () => context.push('/guessing-levels'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildXPBadge(WidgetRef ref) {
    final xpAsync = ref.watch(xpProvider);
    return xpAsync.when(
      data: (xp) => Chip(
        avatar: const Icon(Icons.stars, color: Colors.orange),
        label: Text('$xp XP'),
        backgroundColor: Colors.orange.withValues(alpha: 0.2),
      ),
      loading: () => const Chip(label: Text('...')),
      error: (_, __) => const Chip(label: Text('Error')),
    );
  }
}

class _ModuleCard extends ConsumerWidget {
  final ModuleType module;
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ModuleCard({
    required this.module,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(progressProvider(module));
    
    return KidsCard(
      color: color,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: Colors.white),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          progressAsync.when(
            data: (progress) {
              final totalLevels = AppConstants.beginnerLevels + AppConstants.intermediateLevels + AppConstants.advanceLevels;
              final completedLevels = progress.levelStars.keys.length;
              final progressValue = completedLevels / totalLevels;
              
              return Column(
                children: [
                  LinearProgressIndicator(
                    value: progressValue,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$completedLevels / $totalLevels',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
