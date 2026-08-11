import 'dart:math';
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

class PuzzleGameScreen extends ConsumerStatefulWidget {
  final int level;
  const PuzzleGameScreen({super.key, required this.level});

  @override
  ConsumerState<PuzzleGameScreen> createState() => _PuzzleGameScreenState();
}

class _PuzzleGameScreenState extends ConsumerState<PuzzleGameScreen> {
  int _currentIndex = 0;
  List<Question> _questions = [];
  bool _isLoading = true;
  late ConfettiController _confettiController;
  late DateTime _startTime;

  // Jigsaw Puzzle State
  late int _rows;
  late int _cols;
  late List<int?> _gridState; // Index of piece in that slot
  late List<int> _trayPieces; // Pieces in the bottom tray
  bool _isSolved = false;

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
    final questions = await repo.getQuestions(ModuleType.puzzle, widget.level);
    setState(() {
      _questions = questions;
      _initJigsaw();
      _isLoading = false;
    });
  }

  void _initJigsaw() {
    final question = _questions[_currentIndex];
    final gridParts = (question.options[0]).split(',');
    _rows = int.parse(gridParts[0]);
    _cols = int.parse(gridParts[1]);
    
    int totalPieces = _rows * _cols;
    _gridState = List.filled(totalPieces, null);
    _trayPieces = List.generate(totalPieces, (index) => index)..shuffle();
    _isSolved = false;
  }

  void _moveFromTrayToGrid(int pieceIndex, int slotIndex) {
    if (_isSolved) return;
    setState(() {
      final oldGridPiece = _gridState[slotIndex];
      if (oldGridPiece != null) {
        _trayPieces.add(oldGridPiece);
      }
      _gridState[slotIndex] = pieceIndex;
      _trayPieces.remove(pieceIndex);
    });
    _checkAutoSolve();
  }

  void _moveFromGridToGrid(int pieceIndex, int fromIndex, int toIndex) {
    if (_isSolved) return;
    setState(() {
      final targetPiece = _gridState[toIndex];
      _gridState[toIndex] = pieceIndex;
      _gridState[fromIndex] = targetPiece;
    });
    _checkAutoSolve();
  }

  void _moveFromGridToTray(int pieceIndex, int fromIndex) {
    if (_isSolved) return;
    setState(() {
      _gridState[fromIndex] = null;
      if (!_trayPieces.contains(pieceIndex)) {
        _trayPieces.add(pieceIndex);
      }
    });
  }

  void _checkAutoSolve() {
    if (_gridState.every((element) => element != null)) {
      _checkSolution(isAuto: true);
    }
  }

  void _checkSolution({bool isAuto = false}) {
    bool isCorrect = true;
    for (int i = 0; i < _gridState.length; i++) {
      if (_gridState[i] != i) {
        isCorrect = false;
        break;
      }
    }

    if (isCorrect) {
      _handleWin();
    } else if (!isAuto) {
      _handleWrong();
    }
  }

  void _handleWin() {
    _confettiController.play();
    AudioService.playCorrect();
    setState(() => _isSolved = true);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Correct! Level Complete ✨'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) _finishGame();
    });
  }

  void _handleWrong() {
    AudioService.playWrong();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Wrong Arrangement 🧐'),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 1),
      ),
    );
  }

  Future<void> _finishGame() async {
    int stars = 3; 
    AudioService.playLevelComplete();
    
    // Reactive progress update
    final progressAsync = ref.read(progressProvider(ModuleType.puzzle));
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
        module: ModuleType.puzzle,
        currentLevel: nextLevel,
        levelStars: newStars,
        totalXP: progress.totalXP + (stars * AppConstants.xpPerStar),
      );
      
      await ref.read(progressProvider(ModuleType.puzzle).notifier).saveProgress(updatedProgress);
      await ref.read(xpProvider.notifier).updateXP(stars * AppConstants.xpPerStar);
    }

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Level Complete! 🏆'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Great job completing the jigsaw!'),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) => const Icon(Icons.star, size: 40, color: Colors.amber)),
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
          ElevatedButton(
            onPressed: () {
              context.pop();
              context.pushReplacement('/puzzle-game/${widget.level + 1}');
            },
            child: const Text('Next'),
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
        title: Text('Puzzle Level ${widget.level}'),
        backgroundColor: AppConstants.puzzleColor,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const Text(
                  'Reference Image:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    width: 120,
                    height: 120 / (_cols / _rows),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(question.question, fit: BoxFit.fill),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Drag pieces to the grid!',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                // Jigsaw Grid
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 350, maxHeight: 500),
                    child: AspectRatio(
                      aspectRatio: _cols / _rows,
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[400]!, width: 3),
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.grey[50],
                        ),
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: _cols,
                            crossAxisSpacing: 2,
                            mainAxisSpacing: 2,
                          ),
                          itemCount: _rows * _cols,
                          itemBuilder: (context, index) {
                            return DragTarget<Map<String, dynamic>>(
                              onAcceptWithDetails: (details) {
                                final data = details.data;
                                if (data['fromGrid'] == true) {
                                  _moveFromGridToGrid(data['index'], data['sourceIndex'], index);
                                } else {
                                  _moveFromTrayToGrid(data['index'], index);
                                }
                              },
                              builder: (context, candidateData, rejectedData) {
                                final pieceIndex = _gridState[index];
                                return Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: candidateData.isNotEmpty 
                                          ? Colors.blue 
                                          : Colors.grey[300]!, 
                                      width: 1.5,
                                    ),
                                    color: candidateData.isNotEmpty 
                                        ? Colors.blue[50] 
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: pieceIndex != null
                                      ? Draggable<Map<String, dynamic>>(
                                          data: {'index': pieceIndex, 'fromGrid': true, 'sourceIndex': index},
                                          feedback: SizedBox(
                                            width: 100,
                                            height: 100 / (_cols / _rows),
                                            child: PuzzlePiece(
                                              index: pieceIndex,
                                              rows: _rows,
                                              cols: _cols,
                                              imagePath: question.question,
                                            ),
                                          ),
                                          childWhenDragging: Opacity(
                                            opacity: 0.3,
                                            child: PuzzlePiece(
                                              index: pieceIndex,
                                              rows: _rows,
                                              cols: _cols,
                                              imagePath: question.question,
                                            ),
                                          ),
                                          child: PuzzlePiece(
                                            index: pieceIndex,
                                            rows: _rows,
                                            cols: _cols,
                                            imagePath: question.question,
                                          ),
                                        )
                                      : Center(
                                          child: Icon(
                                            Icons.add_photo_alternate_outlined, 
                                            color: Colors.grey[300],
                                            size: 24,
                                          ),
                                        ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                // Bottom Pieces Row / Tray
                const Text('Your Pieces:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                DragTarget<Map<String, dynamic>>(
                  onAcceptWithDetails: (details) {
                    final data = details.data;
                    if (data['fromGrid'] == true) {
                      _moveFromGridToTray(data['index'], data['sourceIndex']);
                    }
                  },
                  builder: (context, candidateData, rejectedData) {
                    return Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: candidateData.isNotEmpty ? Colors.grey[100] : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _trayPieces.length,
                        itemBuilder: (context, index) {
                          final pieceIndex = _trayPieces[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                            child: Draggable<Map<String, dynamic>>(
                              data: {'index': pieceIndex, 'fromGrid': false},
                              feedback: SizedBox(
                                width: 80,
                                height: 80 / (_cols / _rows),
                                child: PuzzlePiece(
                                  index: pieceIndex,
                                  rows: _rows,
                                  cols: _cols,
                                  imagePath: question.question,
                                ),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.3,
                                child: SizedBox(
                                  width: 80,
                                  height: 80 / (_cols / _rows),
                                  child: PuzzlePiece(
                                    index: pieceIndex,
                                    rows: _rows,
                                    cols: _cols,
                                    imagePath: question.question,
                                  ),
                                ),
                              ),
                              child: KidsCard(
                                padding: EdgeInsets.zero,
                                child: SizedBox(
                                  width: 80,
                                  height: 80 / (_cols / _rows),
                                  child: PuzzlePiece(
                                    index: pieceIndex,
                                    rows: _rows,
                                    cols: _cols,
                                    imagePath: question.question,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                if (!_isSolved)
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text(
                      'Complete the puzzle to finish!',
                      style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                    ),
                  ),
                const SizedBox(height: 20),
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

class PuzzlePiece extends StatelessWidget {
  final int index;
  final int rows;
  final int cols;
  final String imagePath;

  const PuzzlePiece({
    super.key,
    required this.index,
    required this.rows,
    required this.cols,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double pieceWidth = constraints.maxWidth;
        final double pieceHeight = constraints.maxHeight;
        final int row = index ~/ cols;
        final int col = index % cols;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.white, width: 2.0),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              width: pieceWidth,
              height: pieceHeight,
              child: Stack(
                children: [
                  Positioned(
                    left: -col * pieceWidth,
                    top: -row * pieceHeight,
                    width: pieceWidth * cols,
                    height: pieceHeight * rows,
                    child: Image.asset(
                      imagePath,
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
