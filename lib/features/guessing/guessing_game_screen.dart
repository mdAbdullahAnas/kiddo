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

class GuessingGameScreen extends ConsumerStatefulWidget {
  final int level;
  const GuessingGameScreen({super.key, required this.level});

  @override
  ConsumerState<GuessingGameScreen> createState() => _GuessingGameScreenState();
}

class _GuessingGameScreenState extends ConsumerState<GuessingGameScreen> {
  int _currentIndex = 0;
  int _correctAnswers = 0;
  List<Question> _questions = [];
  bool _isLoading = true;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _loadQuestions();
  }

  @override
  void dispose() {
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
  }

  void _handleAnswer(String answer) {
    bool isCorrect = answer == _questions[_currentIndex].correctAnswer;
    if (isCorrect) {
      _correctAnswers++;
      AudioService.playCorrect();
    } else {
      AudioService.playWrong();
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
    final repo = ref.read(gameRepositoryProvider);
    final score = (_correctAnswers / _questions.length) * 100;
    int stars = score >= 80 ? 3 : (score >= 50 ? 2 : (score >= 20 ? 1 : 0));

    if (stars > 0) {
      _confettiController.play();
      AudioService.playLevelComplete();
      
      final progress = await repo.getProgress(ModuleType.guessing);
      final newStars = Map<int, int>.from(progress.levelStars);
      if (stars > (newStars[widget.level] ?? 0)) {
        newStars[widget.level] = stars;
      }
      
      final nextLevel = (stars > 0 && widget.level == progress.currentLevel) 
          ? widget.level + 1 
          : progress.currentLevel;

      final updatedProgress = UserProgress(
        module: ModuleType.guessing,
        currentLevel: nextLevel,
        levelStars: newStars,
        totalXP: progress.totalXP + (_correctAnswers * 20),
      );
      
      await repo.saveProgress(updatedProgress);
      await repo.updateXP(_correctAnswers * 20);
    }

    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(stars > 0 ? 'Great Thinking!' : 'Keep Practicing!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('You got $_correctAnswers / ${_questions.length} correct!'),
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
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final question = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Guessing Level ${widget.level}'),
        backgroundColor: AppConstants.guessingColor,
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: (_currentIndex + 1) / _questions.length,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(6),
                  backgroundColor: Colors.grey[200],
                  valueColor: const AlwaysStoppedAnimation<Color>(AppConstants.guessingColor),
                ),
                const SizedBox(height: 48),
                Expanded(
                  child: KidsCard(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.psychology, size: 80, color: AppConstants.guessingColor)
                              .animate(onPlay: (controller) => controller.repeat())
                              .shimmer(duration: 2.seconds),
                          const SizedBox(height: 24),
                          Text(
                            question.question,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                          ).animate().fadeIn().scale(),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 2,
                  childAspectRatio: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  children: question.options.map<Widget>((opt) {
                    return KidsButton(
                      text: opt,
                      onPressed: () => _handleAnswer(opt),
                      color: AppConstants.guessingColor,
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
