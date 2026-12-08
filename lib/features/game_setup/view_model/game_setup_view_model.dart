import 'package:flutter/material.dart';

import '../../../core/validation/validators.dart';
import '../../home/model/game_mode.dart';
import '../model/game_settings.dart';
import '../repository/game_setup_repository.dart';

/// State for the Game Setup screen.
///
/// Every choice and every name field lives here, so rotating the phone
/// keeps what the player already picked or typed.
class GameSetupViewModel extends ChangeNotifier {
  GameSetupViewModel({
    required this.mode,
    required GameSetupRepository repository,
  })  : categories = repository.getCategories(),
        difficulties = repository.getDifficulties() {
    category = categories.first;
    difficulty = difficulties[1];
  }

  static const minPlayers = 2;
  static const maxPlayers = 4;

  final GameMode mode;
  final List<String> categories;
  final List<String> difficulties;

  late String category;
  late String difficulty;
  int questionCount = 10;
  int playerCount = minPlayers;

  /// Four name fields are created once; only [playerCount] are shown.
  final List<TextEditingController> nameControllers = List.generate(
    maxPlayers,
    (index) => TextEditingController(text: 'Player ${index + 1}'),
  );

  /// Friend's nickname, used only in "challenge a friend" mode.
  final friendController = TextEditingController();

  String? errorMessage;

  bool get isPassAndPlay => mode == GameMode.passAndPlay;
  bool get isChallenge => mode == GameMode.challenge;

  List<String> get playerNames => [
        for (var i = 0; i < playerCount; i++) nameControllers[i].text.trim(),
      ];

  void selectCategory(String value) {
    category = value;
    notifyListeners();
  }

  void selectDifficulty(String value) {
    difficulty = value;
    notifyListeners();
  }

  void setQuestionCount(int value) {
    questionCount = value;
    notifyListeners();
  }

  void setPlayerCount(int value) {
    playerCount = value;
    notifyListeners();
  }

  /// Checks the choices. Returns the [GameSettings] to start the match,
  /// or `null` (and sets [errorMessage]) when something is wrong.
  GameSettings? buildSettings() {
    String? error = Validators.questionCount(questionCount);
    if (error == null && isPassAndPlay) {
      error = Validators.playerNames(playerNames);
    }
    if (error == null && isChallenge) {
      error = Validators.nickname(friendController.text);
    }

    errorMessage = error;
    notifyListeners();
    if (error != null) {
      return null;
    }

    return GameSettings(
      mode: mode,
      category: category,
      difficulty: difficulty,
      questionCount: questionCount,
      players: isPassAndPlay ? playerNames : const ['You'],
    );
  }

  @override
  void dispose() {
    for (final controller in nameControllers) {
      controller.dispose();
    }
    friendController.dispose();
    super.dispose();
  }
}
