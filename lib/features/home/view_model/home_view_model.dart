import 'package:flutter/foundation.dart';

import '../model/daily_challenge.dart';
import '../model/game_mode.dart';
import '../repository/home_repository.dart';

/// State for the Home screen.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({required HomeRepository repository})
      : streak = repository.getStreak(),
        dailyChallenge = repository.getDailyChallenge(),
        modes = repository.getModes();

  final int streak;
  final DailyChallenge dailyChallenge;
  final List<GameMode> modes;

  /// The last mode the player tapped. Kept here so it survives rotation.
  GameMode? selectedMode;

  void selectMode(GameMode mode) {
    selectedMode = mode;
    notifyListeners();
  }
}
