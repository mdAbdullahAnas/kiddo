import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/kids_widgets.dart';
import '../../services/service_locator.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  title: 'Math',
                  icon: Icons.add_circle,
                  color: AppConstants.mathColor,
                  onTap: () => context.push('/math-levels'),
                ),
                _ModuleCard(
                  title: 'Geometry',
                  icon: Icons.category,
                  color: AppConstants.geometryColor,
                  onTap: () => context.push('/geometry-levels'),
                ),
                _ModuleCard(
                  title: 'IQ Test',
                  icon: Icons.psychology,
                  color: AppConstants.iqColor,
                  onTap: () {},
                ),
                _ModuleCard(
                  title: 'Puzzle',
                  icon: Icons.extension,
                  color: AppConstants.puzzleColor,
                  onTap: () {},
                ),
                _ModuleCard(
                  title: 'Matching',
                  icon: Icons.link,
                  color: AppConstants.matchingColor,
                  onTap: () => context.push('/matching-levels'),
                ),
                _ModuleCard(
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
    final xpFuture = ref.watch(gameRepositoryProvider).getTotalXP();
    return FutureBuilder<int>(
      future: xpFuture,
      builder: (context, snapshot) {
        return Chip(
          avatar: const Icon(Icons.stars, color: Colors.orange),
          label: Text('${snapshot.data ?? 0} XP'),
          backgroundColor: Colors.orange.withValues(alpha: 0.2),
        );
      },
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ModuleCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
          const LinearProgressIndicator(
            value: 0.1,
            backgroundColor: Colors.white24,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ],
      ),
    );
  }
}
