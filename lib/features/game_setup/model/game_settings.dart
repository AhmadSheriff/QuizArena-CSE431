import '../../home/model/game_mode.dart';
import '../../question/model/question.dart';

/// Everything the player chose before the match starts.
///
/// Game Setup builds this object and passes it to the Question screen
/// as the route argument.
class GameSettings {
  const GameSettings({
    required this.mode,
    required this.category,
    required this.difficulty,
    required this.questionCount,
    required this.players,
    this.customQuestions,
  });

  final GameMode mode;
  final String category;
  final String difficulty;
  final int questionCount;

  /// One name for solo play, two to four names for pass-and-play.
  final List<String> players;

  /// Set when the match plays a custom pack instead of sample questions.
  final List<Question>? customQuestions;

  bool get isMultiplayer => players.length > 1;

  /// Used when the Question screen is opened without settings.
  static const sample = GameSettings(
    mode: GameMode.solo,
    category: 'General Knowledge',
    difficulty: 'medium',
    questionCount: 10,
    players: ['You'],
  );
}
