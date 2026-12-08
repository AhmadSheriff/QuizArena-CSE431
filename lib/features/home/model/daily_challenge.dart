/// Today's challenge shown on the Home screen.
class DailyChallenge {
  const DailyChallenge({
    required this.category,
    required this.difficulty,
    required this.questionCount,
    required this.bonusPoints,
  });

  final String category;
  final String difficulty;
  final int questionCount;
  final int bonusPoints;
}
