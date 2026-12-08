class Question {
  const Question({
    required this.text,
    required this.options,
    required this.correctIndex,
    this.category = 'General Knowledge',
    this.difficulty = 'medium',
  });

  final String text;
  final List<String> options;
  final int correctIndex;
  final String category;
  final String difficulty;

  String get correctAnswer => options[correctIndex];

  bool isCorrect(int? index) => index == correctIndex;
}
