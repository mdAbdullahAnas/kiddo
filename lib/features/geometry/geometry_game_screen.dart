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

class GeometryGameScreen extends ConsumerStatefulWidget {
  final int level;
  const GeometryGameScreen({super.key, required this.level});

  @override
  ConsumerState<GeometryGameScreen> createState() => _GeometryGameScreenState();
}

class _GeometryGameScreenState extends ConsumerState<GeometryGameScreen> {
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
    final questions = await repo.getQuestions(ModuleType.geometry, widget.level);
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
        const SnackBar(content: Text('Correct! 🎉'), duration: Duration(milliseconds: 500), backgroundColor: Colors.green),
      );
    } else {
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
    final totalTime = DateTime.now().difference(_startTime);
    final repo = ref.read(gameRepositoryProvider);
    final score = (_correctAnswers / _questions.length) * 100;
    int stars = 0;
    if (score >= 90) stars = 3;
    else if (score >= 70) stars = 2;
    else if (score >= 50) stars = 1;

    if (stars > 0) {
      _confettiController.play();
      AudioService.playLevelComplete();
      
      final progress = await repo.getProgress(ModuleType.geometry);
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
      
      await repo.saveProgress(updatedProgress);
      await repo.updateXP((_correctAnswers * AppConstants.xpPerCorrectAnswer) + (stars * AppConstants.xpPerStar));
      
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
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: (_currentIndex + 1) / _questions.length,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(6),
                ),
                const SizedBox(height: 24),
                Text(
                  question.question,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                if (question.imageUrl != null)
                  Expanded(
                    child: KidsCard(
                      child: Image.asset(
                        question.imageUrl!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                GridView.count(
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
