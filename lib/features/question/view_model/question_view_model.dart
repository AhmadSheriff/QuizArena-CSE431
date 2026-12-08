import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../game_setup/model/game_settings.dart';
import '../model/answer_record.dart';
import '../model/match_session.dart';
import '../repository/question_repository.dart';

enum OptionState { idle, correct, wrong, faded, hidden }

class QuestionViewModel extends ChangeNotifier {
  QuestionViewModel({
    required GameSettings settings,
    required QuestionRepository repository,
    int secondsPerQuestion = 20,
    this.feedbackDelay = const Duration(milliseconds: 1400),
    Random? random,
    DateTime Function()? clock,
  })  : _random = random ?? Random(),
        _now = clock ?? DateTime.now {
    session = MatchSession(
      settings: settings,
      questions: repository.questionsFor(settings),
      secondsPerQuestion: secondsPerQuestion,
    );
    if (session.total == 0) {
      session.finished = true;
      return;
    }
    if (session.deadline == null) session.startQuestion(_now());
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  final Duration feedbackDelay;
  final Random _random;
  final DateTime Function() _now;

  late final MatchSession session;
  Timer? _ticker;
  Timer? _nextTimer;

  int? picked;
  bool locked = false;
  AnswerRecord? lastAnswer;
  Duration? _frozen;

  bool get isFinished => session.finished;
  bool get isMultiplayer => session.settings.isMultiplayer;

  Duration get remaining => _frozen ?? session.remainingAt(_now());

  double get timeFraction {
    final full = session.secondsPerQuestion * 1000;
    return (remaining.inMilliseconds / full).clamp(0.0, 1.0);
  }

  bool get isRunningOut => remaining.inSeconds <= 5;

  bool get canUseFiftyFifty => !locked && session.canUseFiftyFifty;
  bool get canSkip => !locked && session.canSkip;

  OptionState stateOf(int i) {
    if (session.hiddenOptions.contains(i)) return OptionState.hidden;
    if (!locked) return OptionState.idle;
    if (i == session.current.correctIndex) return OptionState.correct;
    if (i == picked) return OptionState.wrong;
    return OptionState.faded;
  }

  void _tick() {
    if (locked || isFinished) return;
    if (remaining == Duration.zero) {
      choose(null);
    } else {
      notifyListeners();
    }
  }

  void choose(int? index) {
    if (locked || isFinished) return;
    if (index != null && session.hiddenOptions.contains(index)) return;
    _frozen = remaining;
    locked = true;
    picked = index;
    lastAnswer = session.answer(index, _now());
    notifyListeners();
    _nextTimer = Timer(feedbackDelay, _goNext);
  }

  void useFiftyFifty() {
    if (!canUseFiftyFifty) return;
    session.useFiftyFifty(_random);
    notifyListeners();
  }

  void skip() {
    if (!canSkip) return;
    lastAnswer = session.skip(_now());
    _goNext();
  }

  void _goNext() {
    _frozen = null;
    locked = false;
    picked = null;
    lastAnswer = null;
    if (!session.advance(_now())) {
      _ticker?.cancel();
    }
    notifyListeners();
  }

  void readAloud() {}

  void listen() {}

  @override
  void dispose() {
    _ticker?.cancel();
    _nextTimer?.cancel();
    super.dispose();
  }
}
