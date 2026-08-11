import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../core/audio/audio_service.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/kids_widgets.dart';
import '../../domain/entities/module_type.dart';
import '../../domain/entities/question.dart';
import '../../domain/entities/user_progress.dart';
import '../../services/service_locator.dart';
import '../../services/progress_provider.dart';

class GuessingGameScreen extends ConsumerStatefulWidget {
  final int level;
  const GuessingGameScreen({super.key, required this.level});

  @override
  ConsumerState<GuessingGameScreen> createState() => _GuessingGameScreenState();
}

class _GuessingGameScreenState extends ConsumerState<GuessingGameScreen> {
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

  Future<void> _loadQuestions() async {
    final repo = ref.read(gameRepositoryProvider);
    final questions = await repo.getQuestions(ModuleType.guessing, widget.level);
    setState(() {
      _questions = questions;
      _isLoading = false;
    });
    _startTimer();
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
        const SnackBar(content: Text('Oops! Incorrect. 😅'), duration: Duration(milliseconds: 500), backgroundColor: Colors.red),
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
int _calculateStars() {
  final time = _secondsElapsed;
  final wrong = _wrongAnswers;
  final lvl = widget.level;

  if (lvl <= 10) {
    // Beginner: 30s/1 wrong -> 3, >30s/2 wrong -> 2, >1 wrong -> 1
    if (time <= 30 && wrong <= 1) return 3;
    if (wrong <= 2) return 2;
    return 1;
  } else if (lvl <= 40) {
    // Intermediate: 25s/1 wrong -> 3, >25s/2 wrong -> 2, >2 wrong -> 1
    if (time <= 25 && wrong <= 1) return 3;
    if (wrong <= 2) return 2;
    return 1;
  } else if (lvl <= 70) {
    // Advance: 20s/1 wrong -> 3, >20s/2 wrong -> 2, >2 wrong -> 1
    if (time <= 20 && wrong <= 1) return 3;
    if (wrong <= 2) return 2;
    return 1;
  } else {
    // Expert: 15s/0 wrong -> 3, >15s/1 wrong -> 2, >1 wrong -> 1
    if (time <= 15 && wrong == 0) return 3;
    if (wrong <= 1) return 2;
    return 1;
  }
}
  String _getCompletionMessage(int stars) {
    if (stars == 3) return '🌟 Outstanding! You earned 3 Stars!';
    if (stars == 2) return '👍 Great Job! You earned 2 Stars!';
    return '💪 Nice effort! You earned 1 Star! Try again for 3!';
  }

  Future<void> _finishGame() async {
    _timer?.cancel();
    int stars = _calculateStars();

    if (stars > 0) {
      _confettiController.play();
      AudioService.playLevelComplete();
      
      final progressAsync = ref.read(progressProvider(ModuleType.guessing));
      if (progressAsync.hasValue) {
        final progress = progressAsync.value!;
        final newStars = Map<int, int>.from(progress.levelStars);
        if (stars > (newStars[widget.level] ?? 0)) {
          newStars[widget.level] = stars;
        }
        
        // Strict requirement: Only allow progression if 3 stars earned
        final nextLevel = (stars == 3 && widget.level == progress.currentLevel) 
            ? widget.level + 1 
            : progress.currentLevel;

        final updatedProgress = UserProgress(
          module: ModuleType.guessing,
          currentLevel: nextLevel,
          levelStars: newStars,
          totalXP: progress.totalXP + (_correctAnswers * 20),
        );
        
        await ref.read(progressProvider(ModuleType.guessing).notifier).saveProgress(updatedProgress);
        await ref.read(xpProvider.notifier).updateXP(_correctAnswers * 20);
      }
    }

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(_getCompletionMessage(stars)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Time: $_secondsElapsed seconds'),
            Text('Mistakes: $_wrongAnswers'),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) => Icon(Icons.star, size: 48, color: i < stars ? Colors.amber : Colors.grey[300])),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              context.pop();
              context.pop();
            },
            child: const Text('Back'),
          ),
          if (stars == 3)
            ElevatedButton(
              onPressed: () {
                context.pop();
                context.pushReplacement('/guessing-game/${widget.level + 1}');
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
        title: Text('Flag Level ${widget.level}'),
        backgroundColor: AppConstants.guessingColor,
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Time: $_secondsElapsed s', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    Text('Mistakes: $_wrongAnswers', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.red)),
                  ],
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: (_currentIndex + 1) / _questions.length,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(6),
                  backgroundColor: Colors.grey[200],
                  valueColor: const AlwaysStoppedAnimation<Color>(AppConstants.guessingColor),
                ),
                const SizedBox(height: 24),
                Text(
                  question.question,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ).animate().fadeIn().scale(),
                const SizedBox(height: 24),
                KidsCard(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: question.imageUrl != null 
                        ? SvgPicture.asset(question.imageUrl!, height: 160)
                        : const Icon(Icons.flag, size: 100, color: AppConstants.guessingColor),
                  ),
                ),
                const SizedBox(height: 30),
                GridView.count(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  crossAxisCount: 2,
                  childAspectRatio: 2.5,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  children: question.options.map<Widget>((opt) => KidsButton(
                    text: opt,
                    onPressed: () => _handleAnswer(opt),
                    color: AppConstants.guessingColor,
                  )).toList(),
                ),
              ],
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
