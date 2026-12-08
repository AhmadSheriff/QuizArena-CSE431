import 'question.dart';

class AnswerRecord {
  const AnswerRecord({
    required this.player,
    required this.question,
    required this.chosenIndex,
    required this.timeTaken,
    required this.points,
    this.skipped = false,
  });

  final String player;
  final Question question;
  final int? chosenIndex;
  final Duration timeTaken;
  final int points;
  final bool skipped;

  bool get isCorrect => question.isCorrect(chosenIndex);
  bool get timedOut => chosenIndex == null && !skipped;

  String? get chosenAnswer =>
      chosenIndex == null ? null : question.options[chosenIndex!];
}
