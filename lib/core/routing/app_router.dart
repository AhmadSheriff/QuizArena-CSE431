import 'package:flutter/material.dart';

import '../../features/auth/view/login_view.dart';
import '../../features/auth/view/recovery_view.dart';
import '../../features/auth/view/register_view.dart';
import '../../features/game_setup/view/game_setup_view.dart';
import '../../features/home/view/home_view.dart';
import '../../features/leaderboard/view/leaderboard_view.dart';
import '../../features/packs/view/packs_view.dart';
import '../../features/question/view/question_view.dart';
import '../../features/results/view/results_view.dart';
import '../../features/splash/view/splash_view.dart';
import '../widgets/placeholder_view.dart';
import 'app_routes.dart';

Route<void> onGenerateAppRoute(RouteSettings settings) {
  final page = switch (settings.name) {
    AppRoutes.splash => const SplashView(),
    AppRoutes.login => const LoginView(),
    AppRoutes.register => const RegisterView(),
    AppRoutes.recovery => const RecoveryView(),
    AppRoutes.home => const HomeView(),
    AppRoutes.setup => const GameSetupView(),
    AppRoutes.question => const QuestionView(),
    AppRoutes.results => const ResultsView(),
    AppRoutes.boards => const LeaderboardView(),
    AppRoutes.packs => const PacksView(),
    _ => const PlaceholderView(title: 'Not found', owner: 'Shell'),
  };

  return MaterialPageRoute<void>(
    settings: settings,
    builder: (context) => page,
  );
}
