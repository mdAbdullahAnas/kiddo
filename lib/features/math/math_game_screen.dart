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

class MathGameScreen extends ConsumerStatefulWidget {
  final int level;
  const MathGameScreen({super.key, required this.level});

  @override
  ConsumerState<MathGameScreen> createState() => _MathGameScreenState();
}

class _MathGameScreenState extends ConsumerState<MathGameScreen> {
  int _currentIndex = 0;
  int _correctAnswers = 0;
  List<Question> _questions = [];
  bool _isLoading = true;
  late ConfettiController _confettiController;
  late DateTime _startTime;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _startTime = DateTime.now();
    _loadQuestions();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    final repo = ref.read(gameRepositoryProvider);
    final questions = await repo.getQuestions(ModuleType.math, widget.level);
    setState(() {
      _questions = questions;
      _isLoading = false;
    });
  }

  void _handleAnswer(String answer) {
    bool isCorrect = answer == _questions[_currentIndex].correctAnswer;
    if (isCorrect) {
      _correctAnswers++;
      AudioService.playCorrect();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Correct! 🎉'),
          duration: Duration(milliseconds: 500),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      AudioService.playWrong();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Oops! Try again next time. 😅'),
          duration: Duration(milliseconds: 500),
          backgroundColor: Colors.red,
        ),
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
    final totalTime = DateTime.now().difference(_startTime);
    final score = (_correctAnswers / _questions.length) * 100;
    int stars = 0;
    if (score >= 90) {
      stars = 3;
    } else if (score >= 70) {
      stars = 2;
    } else if (score >= 50) {
      stars = 1;
    }

    if (stars > 0) {
      _confettiController.play();
      AudioService.playLevelComplete();
      
      // Update progress using reactive provider
      final progressAsync = ref.read(progressProvider(ModuleType.math));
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
          module: ModuleType.math,
          currentLevel: nextLevel,
          levelStars: newStars,
          totalXP: progress.totalXP + (_correctAnswers * AppConstants.xpPerCorrectAnswer) + (stars * AppConstants.xpPerStar),
        );
        
        await ref.read(progressProvider(ModuleType.math).notifier).saveProgress(updatedProgress);
        await ref.read(xpProvider.notifier).updateXP((_correctAnswers * AppConstants.xpPerCorrectAnswer) + (stars * AppConstants.xpPerStar));
      }

      // Wait 3 seconds for audio
      await Future.delayed(const Duration(seconds: 3));
    }

    if (!mounted) {
      return;
    }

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
              context.pop(); // close dialog
              context.pop(); // return to levels
            },
            child: const Text('Back to Levels'),
          ),
          if (stars > 0)
            ElevatedButton(
              onPressed: () {
                context.pop(); // close dialog
                context.pushReplacement('/math-game/${widget.level + 1}');
              },
              child: const Text('Next Level'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final question = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Math Level ${widget.level}'),
        backgroundColor: AppConstants.mathColor,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: (_currentIndex + 1) / _questions.length,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(6),
                ),
                const SizedBox(height: 48),
                KidsCard(
                  child: Container(
                    width: double.infinity,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      question.question,
                      style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 60),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  children: question.options.map<Widget>((opt) {
                    return KidsButton(
                      text: opt,
                      onPressed: () => _handleAnswer(opt),
                      color: Colors.blueAccent,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 48),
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
