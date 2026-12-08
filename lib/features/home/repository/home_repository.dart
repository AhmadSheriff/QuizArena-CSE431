import '../model/daily_challenge.dart';
import '../model/game_mode.dart';

/// Data for the Home screen.
///
/// Milestone 1 returns sample values. Milestone 2 reads the streak from
/// SQLite and the daily challenge from Firestore.
class HomeRepository {
  int getStreak() => 5;

  DailyChallenge getDailyChallenge() {
    return const DailyChallenge(
      category: 'Science',
      difficulty: 'medium',
      questionCount: 10,
      bonusPoints: 200,
    );
  }

  List<GameMode> getModes() => GameMode.values;
}
