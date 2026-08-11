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

class SequenceGameScreen extends ConsumerStatefulWidget {
  final int level;
  const SequenceGameScreen({super.key, required this.level});

  @override
  ConsumerState<SequenceGameScreen> createState() => _SequenceGameScreenState();
}

class _SequenceGameScreenState extends ConsumerState<SequenceGameScreen> {
  int _currentIndex = 0;
  int _correctAnswers = 0;
  List<Question> _questions = [];
  List<String?> _userAnswers = [];
  bool _isLoading = true;
  bool _isReviewMode = false;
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
    final questions = await repo.getQuestions(ModuleType.iq, widget.level);
    setState(() {
      _questions = questions;
      _userAnswers = List.filled(questions.length, null);
      _isLoading = false;
    });
  }

  void _handleAnswer(String answer) {
    if (_isReviewMode) return;

    _userAnswers[_currentIndex] = answer;
    bool isCorrect = answer == _questions[_currentIndex].correctAnswer;
    
    if (isCorrect) {
      _correctAnswers++;
      AudioService.playCorrect();
      _showToast('Brilliant! 🌟', Colors.green);
    } else {
      AudioService.playWrong();
      _showToast('Not quite! Keep going. 🧐', Colors.orange);
    }

    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      _finishGame();
    }
  }

  void _showToast(String message, Color color) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        duration: const Duration(milliseconds: 1500),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: EdgeInsets.only(bottom: MediaQuery.of(context).size.height * 0.4, left: 50, right: 50),
      ),
    );
  }

  Future<void> _finishGame() async {
    final score = (_correctAnswers / _questions.length) * 100;
    int stars = score >= 90 ? 3 : (score >= 70 ? 2 : (score >= 50 ? 1 : 0));

    if (stars > 0) {
      _confettiController.play();
      AudioService.playLevelComplete();
      
      final progressAsync = ref.read(progressProvider(ModuleType.iq));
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
          module: ModuleType.iq,
          currentLevel: nextLevel,
          levelStars: newStars,
          totalXP: progress.totalXP + (_correctAnswers * AppConstants.xpPerCorrectAnswer) + (stars * AppConstants.xpPerStar),
        );
        
        await ref.read(progressProvider(ModuleType.iq).notifier).saveProgress(updatedProgress);
        await ref.read(xpProvider.notifier).updateXP((_correctAnswers * AppConstants.xpPerCorrectAnswer) + (stars * AppConstants.xpPerStar));
      }
    }

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(stars > 0 ? 'Master of Sequences! 🏆' : 'Good Effort! 💪', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('You solved $_correctAnswers / ${_questions.length} sequences!', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) => Icon(Icons.star, size: 48, color: i < stars ? Colors.amber : Colors.grey[300])),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          Column(
            children: [
              KidsButton(
                text: 'See Solutions 💡',
                onPressed: () {
                  context.pop();
                  setState(() {
                    _isReviewMode = true;
                    _currentIndex = 0;
                  });
                },
                color: Colors.blue,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  context.pop();
                  context.pop();
                },
                child: const Text('Back to Levels', style: TextStyle(fontSize: 16)),
              ),
            ],
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final question = _questions[_currentIndex];
    final userAnswer = _userAnswers[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isReviewMode ? 'Solution Review' : 'Sequence Test - Lv ${widget.level}'),
        backgroundColor: AppConstants.iqColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  if (!_isReviewMode)
                    LinearProgressIndicator(
                      value: (_currentIndex + 1) / _questions.length,
                      minHeight: 12,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  if (_isReviewMode)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(12)),
                      child: Text('Reviewing Sequence ${_currentIndex + 1} of ${_questions.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  const SizedBox(height: 32),
                  KidsCard(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
                      child: Column(
                        children: [
                          Text(
                            question.question,
                            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          if (_isReviewMode) ...[
                            const Divider(height: 32),
                            Text('Correct Answer: ${question.correctAnswer}', style: const TextStyle(fontSize: 20, color: Colors.green, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text('Your Answer: ${userAnswer ?? "Skipped"}', style: TextStyle(fontSize: 18, color: userAnswer == question.correctAnswer ? Colors.green : Colors.red)),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.orange[200]!)),
                              child: Text('💡 Explanation:\n${question.explanation}', style: const TextStyle(fontSize: 16, height: 1.4)),
                            ),
                          ]
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  if (!_isReviewMode)
                    GridView.count(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      crossAxisCount: 2,
                      childAspectRatio: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      children: question.options.map<Widget>((opt) {
                        return KidsButton(
                          text: opt,
                          onPressed: () => _handleAnswer(opt),
                          color: Colors.orangeAccent,
                        );
                      }).toList(),
                    ),
                  if (_isReviewMode)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _currentIndex > 0 ? () => setState(() => _currentIndex--) : null,
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Prev'),
                        ),
                        if (_currentIndex == _questions.length - 1)
                          ElevatedButton(
                            onPressed: () => context.pop(),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                            child: const Text('Finish Review'),
                          )
                        else
                          ElevatedButton.icon(
                            onPressed: () => setState(() => _currentIndex++),
                            icon: const Icon(Icons.arrow_forward),
                            label: const Text('Next'),
                          ),
                      ],
                    ),
                  const SizedBox(height: 32),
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
