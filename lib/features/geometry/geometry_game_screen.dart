import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:confetti/confetti.dart';
import 'package:go_router/go_router.dart';
import '../../core/audio/audio_service.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/kids_widgets.dart';
import '../../domain/entities/question.dart';
import '../../domain/entities/user_progress.dart';
import '../../services/service_locator.dart';

import '../../services/progress_provider.dart';

class GeometryGameScreen extends ConsumerStatefulWidget {
  final int level;
  const GeometryGameScreen({super.key, required this.level});

  @override
  ConsumerState<GeometryGameScreen> createState() => _GeometryGameScreenState();
}

class _GeometryGameScreenState extends ConsumerState<GeometryGameScreen> {
  int _currentIndex = 0;
  int _correctAnswers = 0;
  int _wrongAnswers = 0;
  List<Question> _questions = [];
  bool _isLoading = true;
  late ConfettiController _confettiController;
  Timer? _timer;
  int _secondsElapsed = 0;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _loadQuestions();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _confettiController.dispose();
    super.dispose();
  }

  String get _levelCategory {
    if (widget.level <= 10) {
      return 'Beginner';
    } else if (widget.level <= 40) {
      return 'Intermediate';
    } else {
      return 'Advance';
    }
  }

  int get _maxWrongAllowed {
    final lvl = widget.level;
    if (lvl <= 10) {
      return 4;
    } else if (lvl <= 40) {
      return 4;
    } else if (lvl <= 70) {
      return 3;
    } else {
      return 1;
    }
  }

  int get _threeStarTimeLimit {
    final lvl = widget.level;
    if (lvl <= 10) {
      return 40;
    } else if (lvl <= 40) {
      return 35;
    } else if (lvl <= 70) {
      return 28;
    } else {
      return 25;
    }
  }

  int get _threeStarWrongLimit {
    final lvl = widget.level;
    if (lvl <= 40) {
      return 2;
    } else {
      return 0;
    }
  }

  int get _twoStarTimeLimit {
    final lvl = widget.level;
    if (lvl <= 10) {
      return 60;
    } else if (lvl <= 40) {
      return 50;
    } else if (lvl <= 70) {
      return 40;
    } else {
      return 30;
    }
  }

  int get _twoStarWrongLimit {
    final lvl = widget.level;
    if (lvl <= 40) {
      return 3;
    } else if (lvl <= 70) {
      return 1;
    } else {
      return 0;
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _secondsElapsed++;
        });
      }
    });
  }

  int _calculateStars() {
    final time = _secondsElapsed;
    final wrong = _wrongAnswers;
    final lvl = widget.level;

    if (lvl <= 10) {
      // Beginner
      if (time <= 40 && wrong <= 2) {
        return 3;
      }
      if (time <= 60 && wrong <= 3) {
        return 2;
      }
      if (wrong <= 4) {
        return 1;
      }
      return 0;
    } else if (lvl <= 40) {
      // Intermediate
      if (time <= 35 && wrong <= 2) {
        return 3;
      }
      if (time <= 50 && wrong <= 3) {
        return 2;
      }
      if (wrong <= 4) {
        return 1;
      }
      return 0;
    } else if (lvl <= 70) {
      // Advance <= 70
      if (time <= 28 && wrong == 0) {
        return 3;
      }
      if (time <= 40 && wrong <= 1) {
        return 2;
      }
      if (wrong <= 3) {
        return 1;
      }
      return 0;
    } else {
      // Advance > 70
      if (time <= 25 && wrong == 0) {
        return 3;
      }
      if (time <= 30 && wrong == 0) {
        return 2;
      }
      if (wrong <= 1) {
        return 1;
      }
      return 0;
    }
  }

  String _getCompletionMessage(int stars) {
    if (stars == 3) {
      return '🌟 Superb! You got 3 Stars! Fast and accurate!';
    } else if (stars == 2) {
      return '👍 Great Job! Can you do it even faster with fewer mistakes for 3 Stars?';
    } else if (stars == 1) {
      return '💪 Nice effort! Try again to beat the timer and get more Stars!';
    } else {
      return '😅 Too many mistakes! Keep practicing and try again!';
    }
  }

  Future<void> _loadQuestions() async {
    final repo = ref.read(gameRepositoryProvider);
    final questions = await repo.getQuestions(ModuleType.geometry, widget.level);
    setState(() {
      _questions = questions;
      _isLoading = false;
    });
    _startTimer();
  }

  void _handleAnswer(String answer) {
    bool isCorrect = answer == _questions[_currentIndex].correctAnswer;
    if (isCorrect) {
      _correctAnswers++;
      AudioService.playCorrect();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Correct! 🎉'), duration: Duration(milliseconds: 500), backgroundColor: Colors.green),
      );
    } else {
      _wrongAnswers++;
      AudioService.playWrong();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Oops! Try again next time. 😅'), duration: Duration(milliseconds: 500), backgroundColor: Colors.red),
      );
    }

    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      _finishGame();
    }
  }

  Future<void> _finishGame() async {
    _timer?.cancel();
    final totalTime = Duration(seconds: _secondsElapsed);
    int stars = _calculateStars();

    if (stars > 0) {
      _confettiController.play();
      AudioService.playLevelComplete();
      
      final progressAsync = ref.read(progressProvider(ModuleType.geometry));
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
          module: ModuleType.geometry,
          currentLevel: nextLevel,
          levelStars: newStars,
          totalXP: progress.totalXP + (_correctAnswers * AppConstants.xpPerCorrectAnswer) + (stars * AppConstants.xpPerStar),
        );
        
        await ref.read(progressProvider(ModuleType.geometry).notifier).saveProgress(updatedProgress);
        await ref.read(xpProvider.notifier).updateXP((_correctAnswers * AppConstants.xpPerCorrectAnswer) + (stars * AppConstants.xpPerStar));
      }
      
      await Future.delayed(const Duration(seconds: 3));
    }

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(stars > 0 ? 'Level Complete!' : 'Try Again!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('You got $_correctAnswers / ${_questions.length} correct!'),
            const SizedBox(height: 8),
            Text('Time: ${totalTime.inSeconds} seconds'),
            const SizedBox(height: 12),
            Text(
              _getCompletionMessage(stars),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: stars > 0 ? AppConstants.geometryColor : Colors.red,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (i) => Icon(
                  Icons.star,
                  size: 48,
                  color: i < stars ? Colors.amber : Colors.grey[300],
                ),
              ),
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
          if (stars > 0)
            ElevatedButton(
              onPressed: () {
                context.pop();
                context.pushReplacement('/geometry-game/${widget.level + 1}');
              },
              child: const Text('Next Level'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final question = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Geometry Level ${widget.level}'),
        backgroundColor: AppConstants.geometryColor,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  LinearProgressIndicator(
                    value: (_currentIndex + 1) / _questions.length,
                    minHeight: 12,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.timer_outlined, color: AppConstants.geometryColor),
                          const SizedBox(width: 4),
                          Text(
                            '$_secondsElapsed s',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppConstants.geometryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppConstants.geometryColor),
                        ),
                        child: Text(
                          _levelCategory,
                          style: const TextStyle(
                            color: AppConstants.geometryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red),
                          const SizedBox(width: 4),
                          Text(
                            '$_wrongAnswers/$_maxWrongAllowed',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _wrongAnswers > _maxWrongAllowed ? Colors.red : Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '3 ⭐️: <= ${_threeStarTimeLimit}s & ${_threeStarWrongLimit} mistakes | 2 ⭐️: <= ${_twoStarTimeLimit}s & ${_twoStarWrongLimit} mistakes',
                    style: TextStyle(fontSize: 11, color: Colors.grey[600], fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    question.question,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  if (question.imageUrl != null)
                    SizedBox(
                      height: 300,
                      child: KidsCard(
                        child: Image.asset(
                          question.imageUrl!,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  GridView.count(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    childAspectRatio: 2.5,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    children: question.options.map((opt) {
                      return KidsButton(
                        text: opt,
                        onPressed: () => _handleAnswer(opt),
                        color: AppConstants.geometryColor,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
            ),
          ),
        ],
      ),
    );
  }
}
