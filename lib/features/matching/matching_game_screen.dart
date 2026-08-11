import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../core/audio/audio_service.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/kids_widgets.dart';
import '../../domain/entities/module_type.dart';
import '../../domain/entities/question.dart';
import '../../domain/entities/user_progress.dart';
import '../../services/service_locator.dart';

import '../../services/progress_provider.dart';

class MatchingGameScreen extends ConsumerStatefulWidget {
  final int level;
  const MatchingGameScreen({super.key, required this.level});

  @override
  ConsumerState<MatchingGameScreen> createState() => _MatchingGameScreenState();
}

class MatchingItem {
  final String id;
  final String assetPath;
  bool isMatched;
  Offset position;

  MatchingItem({
    required this.id,
    required this.assetPath,
    required this.position,
    this.isMatched = false,
  });
}

class _MatchingGameScreenState extends ConsumerState<MatchingGameScreen> with TickerProviderStateMixin {
  late Question _question;
  bool _isLoading = true;
  late ConfettiController _confettiController;
  List<MatchingItem> _items = [];
  int _mistakes = 0;
  
  // Random movement states
  final Random _random = Random();
  Timer? _movementTimer;

  // Speed and Difficulty based on level
  late int _timerMillis;
  late double _moveDelta;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _initDifficulty();
    _loadQuestions();
  }

  void _initDifficulty() {
    if (widget.level <= 10) {
      _timerMillis = 1000;
      _moveDelta = 0.1;
    } else if (widget.level <= 40) {
      _timerMillis = 700;
      _moveDelta = 0.15;
    } else {
      _timerMillis = 400;
      _moveDelta = 0.2;
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _movementTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    final repo = ref.read(gameRepositoryProvider);
    final questions = await repo.getQuestions(ModuleType.matching, widget.level);
    if (questions.isNotEmpty) {
      _question = questions.first;
      final assetPaths = _question.question.split('|');
      
      _items = [];
      for (int i = 0; i < assetPaths.length; i++) {
        _items.add(MatchingItem(
          id: 'item_$i',
          assetPath: assetPaths[i],
          // Start with random positions anywhere to encourage stacking
          position: Offset(_random.nextDouble() * 0.8, _random.nextDouble() * 0.8),
        ));
      }

      _startMovement();

      setState(() {
        _isLoading = false;
      });
    }
  }

  void _startMovement() {
    _movementTimer = Timer.periodic(Duration(milliseconds: _timerMillis), (timer) {
      if (!mounted) return;
      setState(() {
        for (var item in _items) {
          if (!item.isMatched) {
            item.position = Offset(
              (item.position.dx + (_random.nextDouble() - 0.5) * _moveDelta).clamp(0.0, 0.85),
              (item.position.dy + (_random.nextDouble() - 0.5) * _moveDelta).clamp(0.0, 0.85),
            );
          }
        }
      });
    });
  }

  void _onMatch(MatchingItem dragged, MatchingItem target) {
    if (dragged.id == target.id) return; 
    
    if (dragged.assetPath == target.assetPath) {
      setState(() {
        dragged.isMatched = true;
        target.isMatched = true;
      });
      AudioService.playCorrect();
      
      if (_items.every((item) => item.isMatched)) {
        _finishGame();
      }
    } else {
      _mistakes++;
      AudioService.playWrong();
    }
  }

  Future<void> _finishGame() async {
    _confettiController.play();
    AudioService.playLevelComplete();
    _movementTimer?.cancel();

    // Balanced Scoring logic based on level
    int stars = 0;
    if (_mistakes == 0) {
      stars = 3;
    } else {
      int twoStarThreshold;
      int oneStarThreshold;

      if (widget.level <= 40) {
        twoStarThreshold = 5;
        oneStarThreshold = 10;
      } else if (widget.level <= 50) {
        twoStarThreshold = 4;
        oneStarThreshold = 8;
      } else if (widget.level <= 70) {
        twoStarThreshold = 3;
        oneStarThreshold = 6;
      } else if (widget.level <= 80) {
        twoStarThreshold = 2;
        oneStarThreshold = 4;
      } else {
        // Very tough after level 80
        twoStarThreshold = 1;
        oneStarThreshold = 2;
      }

      if (_mistakes <= twoStarThreshold) {
        stars = 2;
      } else if (_mistakes <= oneStarThreshold) {
        stars = 1;
      } else {
        stars = 0;
      }
    }

    final progressAsync = ref.read(progressProvider(ModuleType.matching));
    if (progressAsync.hasValue) {
      final progress = progressAsync.value!;
      final newStars = Map<int, int>.from(progress.levelStars);
      if (stars > (newStars[widget.level] ?? 0)) {
        newStars[widget.level] = stars;
      }
      
      final nextLevel = (stars > 0 && widget.level == progress.currentLevel) 
          ? widget.level + 1 
          : progress.currentLevel;

      final updatedProgress = UserProgress(
        module: ModuleType.matching,
        currentLevel: nextLevel,
        levelStars: newStars,
        totalXP: progress.totalXP + (stars * 50),
      );
      
      await ref.read(progressProvider(ModuleType.matching).notifier).saveProgress(updatedProgress);
      await ref.read(xpProvider.notifier).updateXP(stars * 50);
    }

    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    final bool unlockedNext = stars > 0; // Fixed: unlock next if any stars

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(unlockedNext ? 'Level Complete!' : 'Try Again!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(unlockedNext 
              ? 'You got $stars stars!' 
              : 'Try again to earn stars!'),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) => Icon(
                Icons.star,
                size: 40,
                color: i < stars ? Colors.amber : Colors.grey[300],
              )),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              context.pop();
              context.pop();
            }, 
            child: const Text('Back to Levels'),
          ),
          if (unlockedNext)
            ElevatedButton(
              onPressed: () {
                context.pop();
                context.pushReplacement('/matching-game/${widget.level + 1}');
              },
              child: const Text('Next Level'),
            )
          else
            ElevatedButton(
              onPressed: () {
                context.pop();
                context.pushReplacement('/matching-game/${widget.level}');
              },
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Pair Match - Lvl ${widget.level}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
        backgroundColor: AppConstants.matchingColor,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                'Mistakes: $_mistakes',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: 0.1,
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5),
                    itemBuilder: (context, index) => const Icon(Icons.favorite, size: 40),
                    itemCount: 50,
                  ),
                ),
              ),
              
              // Matching Items
              ..._items.where((i) => !i.isMatched).map((item) {
                return AnimatedPositioned(
                  key: ValueKey(item.id),
                  duration: Duration(milliseconds: _timerMillis),
                  curve: Curves.linear,
                  left: item.position.dx * constraints.maxWidth,
                  top: item.position.dy * constraints.maxHeight,
                  child: DragTarget<MatchingItem>(
                    onAcceptWithDetails: (details) => _onMatch(details.data, item),
                    builder: (context, candidateData, rejectedData) {
                      return Draggable<MatchingItem>(
                        data: item,
                        feedback: _buildItemWidget(item, true),
                        childWhenDragging: const SizedBox.shrink(),
                        child: _buildItemWidget(item, false),
                      );
                    },
                  ),
                );
              }),

              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildItemWidget(MatchingItem item, bool isDragging) {
    // Determine size based on difficulty/level to manage screen real estate
    double size = widget.level <= 10 ? 100 : (widget.level <= 40 ? 80 : 60);

    return Material(
      color: Colors.transparent,
      child: Container(
        height: size,
        width: size,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDragging ? 0.3 : 0.1),
              blurRadius: isDragging ? 15 : 5,
              offset: Offset(0, isDragging ? 8 : 2),
            ),
          ],
          border: Border.all(color: AppConstants.matchingColor.withOpacity(0.5), width: 1.5),
        ),
        child: Image.asset(
          item.assetPath,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

