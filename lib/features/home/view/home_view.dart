import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/voice_buttons.dart';
import '../../game_setup/model/game_settings.dart';
import '../model/game_mode.dart';
import '../repository/home_repository.dart';
import '../view_model/home_view_model.dart';

/// Home: streak, daily challenge and the four game modes.
///
/// Phone portrait: everything stacked, modes in a list.
/// Wide: streak beside the daily challenge, modes in a 2×2 grid.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeViewModel(repository: HomeRepository()),
      child: const _HomePage(),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Arena'),
        actions: [
          const VoiceButtons(),
          IconButton(
            tooltip: 'Leaderboards and profile',
            icon: const Icon(Icons.leaderboard),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.boards),
          ),
        ],
      ),
      body: const SafeArea(
        child: ResponsiveLayout(
          narrow: _NarrowHome(),
          wide: _WideHome(),
        ),
      ),
    );
  }
}

class _NarrowHome extends StatelessWidget {
  const _NarrowHome();

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final viewModel = context.watch<HomeViewModel>();

    return ListView(
      padding: EdgeInsets.all(spacing.md),
      children: [
        const _StreakCard(),
        SizedBox(height: spacing.md),
        const _DailyChallengeCard(),
        SizedBox(height: spacing.lg),
        const _SectionTitle('Game modes'),
        for (final mode in viewModel.modes)
          Padding(
            padding: EdgeInsets.only(bottom: spacing.sm),
            child: _ModeCard(mode: mode),
          ),
      ],
    );
  }
}

class _WideHome extends StatelessWidget {
  const _WideHome();

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final viewModel = context.watch<HomeViewModel>();

    return ListView(
      padding: EdgeInsets.all(spacing.lg),
      children: [
        // IntrinsicHeight makes both cards as tall as the taller one.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Expanded(child: _StreakCard()),
              SizedBox(width: spacing.md),
              const Expanded(child: _DailyChallengeCard()),
            ],
          ),
        ),
        SizedBox(height: spacing.lg),
        const _SectionTitle('Game modes'),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: spacing.sm,
          crossAxisSpacing: spacing.sm,
          childAspectRatio: 4,
          children: [
            for (final mode in viewModel.modes) _ModeCard(mode: mode),
          ],
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.of(context).sm),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard();

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final theme = Theme.of(context);
    final streak = context.watch<HomeViewModel>().streak;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Row(
          children: [
            Icon(
              Icons.local_fire_department,
              size: spacing.xxl,
              color: theme.colorScheme.secondary,
            ),
            SizedBox(width: spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('$streak-day streak',
                      style: theme.textTheme.titleLarge),
                  SizedBox(height: spacing.xs),
                  Text('Play today to keep it going',
                      style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyChallengeCard extends StatelessWidget {
  const _DailyChallengeCard();

  void _playDailyChallenge(BuildContext context) {
    final daily = context.read<HomeViewModel>().dailyChallenge;
    final settings = GameSettings(
      mode: GameMode.solo,
      category: daily.category,
      difficulty: daily.difficulty,
      questionCount: daily.questionCount,
      players: const ['You'],
    );
    Navigator.pushNamed(context, AppRoutes.question, arguments: settings);
  }

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final theme = Theme.of(context);
    final daily = context.watch<HomeViewModel>().dailyChallenge;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Daily challenge', style: theme.textTheme.titleMedium),
            SizedBox(height: spacing.xs),
            Text(
              '${daily.questionCount} ${daily.difficulty} questions '
              'on ${daily.category}',
              style: theme.textTheme.bodyMedium,
            ),
            SizedBox(height: spacing.xs),
            Text(
              '+${daily.bonusPoints} bonus points',
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: theme.colorScheme.secondary),
            ),
            SizedBox(height: spacing.sm),
            FilledButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: const Text('Play now'),
              onPressed: () => _playDailyChallenge(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({required this.mode});

  final GameMode mode;

  void _openMode(BuildContext context) {
    context.read<HomeViewModel>().selectMode(mode);
    if (mode == GameMode.customPack) {
      Navigator.pushNamed(context, AppRoutes.packs);
    } else {
      // The setup screen receives the mode as its route argument.
      Navigator.pushNamed(context, AppRoutes.setup, arguments: mode);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = context.watch<HomeViewModel>().selectedMode == mode;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Center(
        child: ListTile(
          selected: selected,
          leading: Icon(mode.icon),
          title: Text(mode.title),
          subtitle: Text(mode.description),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _openMode(context),
        ),
      ),
    );
  }
}
