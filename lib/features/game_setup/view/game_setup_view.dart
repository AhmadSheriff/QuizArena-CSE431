import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../home/model/game_mode.dart';
import '../repository/game_setup_repository.dart';
import '../view_model/game_setup_view_model.dart';

/// Game Setup: category, difficulty, number of questions, and player names
/// for pass-and-play.
///
/// Phone portrait: one column.
/// Wide: category beside difficulty and count, names in two columns.
class GameSetupView extends StatelessWidget {
  const GameSetupView({super.key, this.mode = GameMode.solo});

  final GameMode mode;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameSetupViewModel(
        mode: mode,
        repository: GameSetupRepository(),
      ),
      child: Scaffold(
        appBar: AppBar(title: Text('${mode.title} setup')),
        body: const SafeArea(
          child: ResponsiveLayout(
            narrow: _NarrowSetup(),
            wide: _WideSetup(),
          ),
        ),
      ),
    );
  }
}

class _NarrowSetup extends StatelessWidget {
  const _NarrowSetup();

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final viewModel = context.watch<GameSetupViewModel>();

    return ListView(
      padding: EdgeInsets.all(spacing.md),
      children: [
        const _CategoryPicker(),
        SizedBox(height: spacing.lg),
        const _DifficultyPicker(),
        SizedBox(height: spacing.lg),
        const _QuestionCountSlider(),
        if (viewModel.isChallenge) const _FriendField(),
        if (viewModel.isPassAndPlay) const _PlayerNames(columns: 1),
        SizedBox(height: spacing.lg),
        const _StartButton(),
      ],
    );
  }
}

class _WideSetup extends StatelessWidget {
  const _WideSetup();

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final viewModel = context.watch<GameSetupViewModel>();

    return ListView(
      padding: EdgeInsets.all(spacing.lg),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(child: _CategoryPicker()),
            SizedBox(width: spacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _DifficultyPicker(),
                  SizedBox(height: spacing.lg),
                  const _QuestionCountSlider(),
                  if (viewModel.isChallenge) const _FriendField(),
                ],
              ),
            ),
          ],
        ),
        if (viewModel.isPassAndPlay) const _PlayerNames(columns: 2),
        SizedBox(height: spacing.lg),
        const _StartButton(),
      ],
    );
  }
}

/// Small bold title above each section.
class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.of(context).sm),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker();

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final viewModel = context.watch<GameSetupViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Label('Category'),
        // Wrap puts the chips on as many lines as needed.
        Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          children: [
            for (final category in viewModel.categories)
              ChoiceChip(
                label: Text(category),
                selected: viewModel.category == category,
                onSelected: (_) => viewModel.selectCategory(category),
              ),
          ],
        ),
      ],
    );
  }
}

class _DifficultyPicker extends StatelessWidget {
  const _DifficultyPicker();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<GameSetupViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Label('Difficulty'),
        SegmentedButton<String>(
          segments: [
            for (final level in viewModel.difficulties)
              ButtonSegment(value: level, label: Text(level)),
          ],
          selected: {viewModel.difficulty},
          onSelectionChanged: (selection) =>
              viewModel.selectDifficulty(selection.first),
        ),
      ],
    );
  }
}

class _QuestionCountSlider extends StatelessWidget {
  const _QuestionCountSlider();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<GameSetupViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Label('Questions: ${viewModel.questionCount}'),
        // The slider only allows 5 to 50, so the count is always valid here.
        Slider(
          value: viewModel.questionCount.toDouble(),
          min: 5,
          max: 50,
          divisions: 45,
          label: '${viewModel.questionCount}',
          onChanged: (value) => viewModel.setQuestionCount(value.round()),
        ),
      ],
    );
  }
}

class _FriendField extends StatelessWidget {
  const _FriendField();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<GameSetupViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Label('Friend to challenge'),
        TextField(
          controller: viewModel.friendController,
          maxLength: 15,
          decoration: const InputDecoration(
            labelText: "Friend's nickname",
            prefixIcon: Icon(Icons.person_search),
          ),
        ),
      ],
    );
  }
}

class _PlayerNames extends StatelessWidget {
  const _PlayerNames({required this.columns});

  /// 1 on phones, 2 on wide screens.
  final int columns;

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final viewModel = context.watch<GameSetupViewModel>();

    // One text field per player.
    final fields = [
      for (var i = 0; i < viewModel.playerCount; i++)
        TextField(
          controller: viewModel.nameControllers[i],
          maxLength: 15,
          decoration: InputDecoration(
            labelText: 'Player ${i + 1} name',
            prefixIcon: const Icon(Icons.person),
          ),
        ),
    ];

    // Put the fields into rows of [columns] fields each.
    final rows = <Widget>[];
    for (var i = 0; i < fields.length; i += columns) {
      final rowFields = fields.skip(i).take(columns).toList();
      rows.add(Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var j = 0; j < columns; j++) ...[
            if (j > 0) SizedBox(width: spacing.md),
            Expanded(
              child: j < rowFields.length
                  ? rowFields[j]
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: spacing.lg),
        const _Label('Players'),
        SegmentedButton<int>(
          segments: [
            for (var count = GameSetupViewModel.minPlayers;
                count <= GameSetupViewModel.maxPlayers;
                count++)
              ButtonSegment(value: count, label: Text('$count players')),
          ],
          selected: {viewModel.playerCount},
          onSelectionChanged: (selection) =>
              viewModel.setPlayerCount(selection.first),
        ),
        SizedBox(height: spacing.md),
        ...rows,
      ],
    );
  }
}

class _StartButton extends StatelessWidget {
  const _StartButton();

  void _start(BuildContext context) {
    final settings = context.read<GameSetupViewModel>().buildSettings();
    if (settings != null) {
      Navigator.pushNamed(context, AppRoutes.question, arguments: settings);
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final theme = Theme.of(context);
    final error = context.watch<GameSetupViewModel>().errorMessage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null)
          Padding(
            padding: EdgeInsets.only(bottom: spacing.sm),
            child: Text(
              error,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.error),
            ),
          ),
        FilledButton.icon(
          icon: const Icon(Icons.play_arrow),
          label: const Text('Start game'),
          onPressed: () => _start(context),
        ),
      ],
    );
  }
}
