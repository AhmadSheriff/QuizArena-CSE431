import '../../game_setup/model/game_settings.dart';
import '../model/question.dart';

class QuestionRepository {
  List<Question> questionsFor(GameSettings settings) {
    final custom = settings.customQuestions;
    if (custom != null && custom.isNotEmpty) {
      return _fill(custom, settings.questionCount);
    }

    final wanted = settings.category.toLowerCase();
    final matching = _bank
        .where((q) => q.category.toLowerCase() == wanted)
        .toList();
    final pool = matching.isEmpty ? _bank : matching;

    final picked = _fill(pool, settings.questionCount);
    return [
      for (final q in picked)
        Question(
          text: q.text,
          options: q.options,
          correctIndex: q.correctIndex,
          category: q.category,
          difficulty: settings.difficulty,
        ),
    ];
  }

  List<Question> _fill(List<Question> pool, int count) {
    if (count <= 0) return const [];
    return [for (var i = 0; i < count; i++) pool[i % pool.length]];
  }

  static const _bank = [
    Question(
      category: 'General Knowledge',
      text: 'How many days are there in a leap year?',
      options: ['364', '365', '366', '367'],
      correctIndex: 2,
    ),
    Question(
      category: 'General Knowledge',
      text: 'Which colour do you get by mixing blue and yellow?',
      options: ['Green', 'Purple', 'Orange', 'Brown'],
      correctIndex: 0,
    ),
    Question(
      category: 'General Knowledge',
      text: 'What is the largest ocean on Earth?',
      options: ['Atlantic', 'Indian', 'Arctic', 'Pacific'],
      correctIndex: 3,
    ),
    Question(
      category: 'Science',
      text: 'What is the chemical symbol for gold?',
      options: ['Ag', 'Au', 'Gd', 'Go'],
      correctIndex: 1,
    ),
    Question(
      category: 'Science',
      text: 'Which planet is known as the Red Planet?',
      options: ['Venus', 'Jupiter', 'Mars', 'Mercury'],
      correctIndex: 2,
    ),
    Question(
      category: 'Science',
      text: 'What gas do plants absorb from the air?',
      options: ['Oxygen', 'Carbon dioxide', 'Nitrogen', 'Hydrogen'],
      correctIndex: 1,
    ),
    Question(
      category: 'History',
      text: 'In which year did the Suez Canal open?',
      options: ['1859', '1869', '1882', '1956'],
      correctIndex: 1,
    ),
    Question(
      category: 'History',
      text: 'Who was the first person to walk on the Moon?',
      options: ['Buzz Aldrin', 'Yuri Gagarin', 'Neil Armstrong', 'John Glenn'],
      correctIndex: 2,
    ),
    Question(
      category: 'Geography',
      text: 'Which river is the longest in Africa?',
      options: ['Congo', 'Niger', 'Nile', 'Zambezi'],
      correctIndex: 2,
    ),
    Question(
      category: 'Geography',
      text: 'What is the capital of Japan?',
      options: ['Osaka', 'Kyoto', 'Seoul', 'Tokyo'],
      correctIndex: 3,
    ),
    Question(
      category: 'Sports',
      text: 'How many players does a football team have on the pitch?',
      options: ['9', '10', '11', '12'],
      correctIndex: 2,
    ),
    Question(
      category: 'Sports',
      text: 'In which sport is the term "love" used for a score of zero?',
      options: ['Tennis', 'Golf', 'Cricket', 'Squash'],
      correctIndex: 0,
    ),
    Question(
      category: 'Movies',
      text: 'Which film won the first Academy Award for Best Picture?',
      options: ['Wings', 'Sunrise', 'Metropolis', 'The Jazz Singer'],
      correctIndex: 0,
    ),
    Question(
      category: 'Music',
      text: 'How many keys does a standard piano have?',
      options: ['76', '82', '88', '92'],
      correctIndex: 2,
    ),
    Question(
      category: 'Computers',
      text: 'Which company develops the Flutter framework?',
      options: ['Apple', 'Microsoft', 'Meta', 'Google'],
      correctIndex: 3,
    ),
    Question(
      category: 'Computers',
      text: 'What does "HTTP" stand for?',
      options: [
        'HyperText Transfer Protocol',
        'High Transfer Text Process',
        'Hosted Text Transport Path',
        'HyperTool Transfer Program',
      ],
      correctIndex: 0,
    ),
  ];
}
