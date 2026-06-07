import 'package:equatable/equatable.dart';

class Question extends Equatable {
  final String id;
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String? imageUrl;
  final String? audioUrl;

  const Question({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
    this.imageUrl,
    this.audioUrl,
  });

  @override
  List<Object?> get props => [id, question, options, correctAnswer, imageUrl, audioUrl];
}
