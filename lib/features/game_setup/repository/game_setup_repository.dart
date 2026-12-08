/// Choices offered on the Game Setup screen.
///
/// Milestone 1 uses a fixed category list. Milestone 2 loads the categories
/// from the Open Trivia Database API (and caches them in SQLite).
class GameSetupRepository {
  List<String> getCategories() {
    return const [
      'General Knowledge',
      'Science',
      'History',
      'Geography',
      'Sports',
      'Movies',
      'Music',
      'Computers',
    ];
  }

  List<String> getDifficulties() => const ['easy', 'medium', 'hard'];
}
