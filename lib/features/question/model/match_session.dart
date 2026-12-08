import 'dart:math';

import '../../game_setup/model/game_settings.dart';
import 'answer_record.dart';
import 'question.dart';

class MatchSession {
  MatchSession({
    required this.settings,
    required this.questions,
    this.secondsPerQuestion = 20,
  })  : scores = {for (final p in settings.players) p: 0},
        streaks = {for (final p in settings.players) p: 0};

  static const basePoints = 100;
  static const pointsPerSecondLeft = 5;
  static const streakBonus = 20;

  final GameSettings settings;
  final List<Question> questions;
  final int secondsPerQuestion;

  final Map<String, int> scores;
  final Map<String, int> streaks;
  final List<AnswerRecord> answers = [];
  final Set<String> fiftyFiftyUsedBy = {};
  final Set<String> skipUsedBy = {};

  int index = 0;
  Set<int> hiddenOptions = {};
  DateTime? deadline;
  bool finished = false;

  Question get current => questions[index];
  int get total => questions.length;
  bool get isLast => index >= total - 1;

  String get currentPlayer =>
      settings.players[index % settings.players.length];
  int get currentScore => scores[currentPlayer] ?? 0;
  int get currentStreak => streaks[currentPlayer] ?? 0;

  bool get canUseFiftyFifty => !fiftyFiftyUsedBy.contains(currentPlayer);
  bool get canSkip => !skipUsedBy.contains(currentPlayer);

  String get leader => scores.entries
      .reduce((best, e) => e.value > best.value ? e : best)
      .key;

  int get correctCount => answers.where((a) => a.isCorrect).length;

  Duration remainingAt(DateTime now) {
    final end = deadline;
    if (end == null) return Duration(seconds: secondsPerQuestion);
    final left = end.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  void startQuestion(DateTime now) {
    hiddenOptions = {};
    deadline = now.add(Duration(seconds: secondsPerQuestion));
  }

  static int pointsFor({required Duration remaining, required int streak}) {
    final bonus = streak > 1 ? (streak - 1) * streakBonus : 0;
    return basePoints + remaining.inSeconds * pointsPerSecondLeft + bonus;
  }

  AnswerRecord answer(int? chosen, DateTime now) {
    final player = currentPlayer;
    final left = remainingAt(now);
    final right = current.isCorrect(chosen);
    var points = 0;

    if (right) {
      final streak = (streaks[player] ?? 0) + 1;
      streaks[player] = streak;
      points = pointsFor(remaining: left, streak: streak);
      scores[player] = (scores[player] ?? 0) + points;
    } else {
      streaks[player] = 0;
    }

    final record = AnswerRecord(
      player: player,
      question: current,
      chosenIndex: chosen,
      timeTaken: Duration(seconds: secondsPerQuestion) - left,
      points: points,
    );
    answers.add(record);
    return record;
  }

  AnswerRecord skip(DateTime now) {
    skipUsedBy.add(currentPlayer);
    final record = AnswerRecord(
      player: currentPlayer,
      question: current,
      chosenIndex: null,
      timeTaken: Duration(seconds: secondsPerQuestion) - remainingAt(now),
      points: 0,
      skipped: true,
    );
    answers.add(record);
    return record;
  }

  Set<int> useFiftyFifty(Random random) {
    fiftyFiftyUsedBy.add(currentPlayer);
    final wrong = [
      for (var i = 0; i < current.options.length; i++)
        if (i != current.correctIndex) i,
    ]..shuffle(random);
    hiddenOptions = wrong.take(2).toSet();
    return hiddenOptions;
  }

  bool advance(DateTime now) {
    if (isLast) {
      finished = true;
      deadline = null;
      return false;
    }
    index++;
    startQuestion(now);
    return true;
  }
}
