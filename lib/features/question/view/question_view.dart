import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../game_setup/model/game_settings.dart';
import '../repository/question_repository.dart';
import '../view_model/question_view_model.dart';
import 'answer_option_tile.dart';

class QuestionView extends StatelessWidget {
  const QuestionView({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final settings = args is GameSettings ? args : GameSettings.sample;

    return ChangeNotifierProvider(
      create: (_) => QuestionViewModel(
        settings: settings,
        repository: QuestionRepository(),
      ),
      child: const _QuestionPage(),
    );
  }
}

class _QuestionPage extends StatefulWidget {
  const _QuestionPage();

  @override
  State<_QuestionPage> createState() => _QuestionPageState();
}

class _QuestionPageState extends State<_QuestionPage> {
  QuestionViewModel? _viewModel;
  bool _leaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_viewModel == null) {
      _viewModel = context.read<QuestionViewModel>();
      _viewModel!.addListener(_onChange);
    }
  }

  @override
  void dispose() {
    _viewModel?.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    final vm = _viewModel;
    if (vm == null || !vm.isFinished || _leaving) return;
    _leaving = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.results,
        arguments: vm.session,
      );
    });
  }

  Future<void> _askToQuit() async {
    final quit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave this match?'),
        content: const Text('Your score for this match will not be saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep playing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (quit == true && mounted) {
      _leaving = true;
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<QuestionViewModel>();
    final session = vm.session;
    final title = session.total == 0
        ? 'Question'
        : 'Question ${session.index + 1} of ${session.total}';

    return PopScope(
      canPop: _leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askToQuit();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Leave match',
            icon: const Icon(Icons.close),
            onPressed: _askToQuit,
          ),
          title: Text(title),
          actions: [
            IconButton(
              tooltip: 'Read question aloud',
              icon: const Icon(Icons.volume_up_outlined),
              onPressed: vm.readAloud,
            ),
            IconButton(
              tooltip: 'Answer by voice',
              icon: const Icon(Icons.mic_none),
              onPressed: vm.listen,
            ),
          ],
        ),
        body: SafeArea(
          child: session.total == 0
              ? const _EmptyMatch()
              : const ResponsiveLayout(
                  narrow: _NarrowBody(),
                  wide: _WideBody(),
                ),
        ),
      ),
    );
  }
}

class _NarrowBody extends StatelessWidget {
  const _NarrowBody();

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);

    return ListView(
      padding: EdgeInsets.all(spacing.md),
      children: [
        const _MatchHeader(),
        SizedBox(height: spacing.md),
        const _Countdown(),
        SizedBox(height: spacing.lg),
        const _QuestionCard(),
        SizedBox(height: spacing.lg),
        const _AnswerColumn(),
        SizedBox(height: spacing.md),
        const _Lifelines(),
      ],
    );
  }
}

class _WideBody extends StatelessWidget {
  const _WideBody();

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);

    return Padding(
      padding: EdgeInsets.all(spacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: ListView(
              children: [
                const _MatchHeader(),
                SizedBox(height: spacing.md),
                const _Countdown(),
                SizedBox(height: spacing.lg),
                const _QuestionCard(),
                SizedBox(height: spacing.lg),
                const _Lifelines(),
              ],
            ),
          ),
          SizedBox(width: spacing.lg),
          const Expanded(
            flex: 3,
            child: Center(
              child: SingleChildScrollView(child: _AnswerGrid()),
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchHeader extends StatelessWidget {
  const _MatchHeader();

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final scheme = Theme.of(context).colorScheme;
    final vm = context.watch<QuestionViewModel>();
    final session = vm.session;
    final question = session.current;

    return Wrap(
      spacing: spacing.sm,
      runSpacing: spacing.sm,
      children: [
        if (vm.isMultiplayer)
          Chip(
            avatar: const Icon(Icons.person),
            label: Text("${session.currentPlayer}'s turn"),
          ),
        Chip(label: Text(question.category)),
        Chip(label: Text(_capitalize(question.difficulty))),
        Chip(
          avatar: Icon(Icons.star_rounded, color: scheme.secondary),
          label: Text('${session.currentScore} pts'),
        ),
        if (session.currentStreak > 1)
          Chip(
            avatar: Icon(
              Icons.local_fire_department,
              color: scheme.secondary,
            ),
            label: Text('${session.currentStreak} in a row'),
          ),
      ],
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _Countdown extends StatelessWidget {
  const _Countdown();

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final theme = Theme.of(context);
    final vm = context.watch<QuestionViewModel>();
    final color =
        vm.isRunningOut ? theme.colorScheme.error : theme.colorScheme.primary;

    return Row(
      children: [
        Icon(Icons.timer_outlined, color: color),
        SizedBox(width: spacing.sm),
        Expanded(
          child: LinearProgressIndicator(
            value: vm.timeFraction,
            color: color,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            minHeight: spacing.sm,
            borderRadius: BorderRadius.circular(spacing.xs),
          ),
        ),
        SizedBox(width: spacing.md),
        Text(
          '${vm.remaining.inSeconds}s',
          style: theme.textTheme.titleMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard();

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final theme = Theme.of(context);
    final vm = context.watch<QuestionViewModel>();
    final answer = vm.lastAnswer;

    String? feedback;
    Color? feedbackColor;
    if (answer != null) {
      if (answer.isCorrect) {
        feedback = 'Correct! +${answer.points}';
        feedbackColor = theme.colorScheme.primary;
      } else if (answer.timedOut) {
        feedback = "Time's up. Answer: ${answer.question.correctAnswer}";
        feedbackColor = theme.colorScheme.error;
      } else {
        feedback = 'Wrong. Answer: ${answer.question.correctAnswer}';
        feedbackColor = theme.colorScheme.error;
      }
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: Column(
          children: [
            Text(
              vm.session.current.text,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            if (feedback != null) ...[
              SizedBox(height: spacing.md),
              Text(
                feedback,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: feedbackColor,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnswerColumn extends StatelessWidget {
  const _AnswerColumn();

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final count = context.watch<QuestionViewModel>().session.current.options.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) SizedBox(height: spacing.sm),
          _Option(index: i),
        ],
      ],
    );
  }
}

class _AnswerGrid extends StatelessWidget {
  const _AnswerGrid();

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);

    Widget row(int first) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _Option(index: first)),
            SizedBox(width: spacing.md),
            Expanded(child: _Option(index: first + 1)),
          ],
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        row(0),
        SizedBox(height: spacing.md),
        row(2),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<QuestionViewModel>();

    return AnswerOptionTile(
      letter: String.fromCharCode(65 + index),
      text: vm.session.current.options[index],
      state: vm.stateOf(index),
      onTap: () => vm.choose(index),
    );
  }
}

class _Lifelines extends StatelessWidget {
  const _Lifelines();

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    final vm = context.watch<QuestionViewModel>();

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: vm.canUseFiftyFifty ? vm.useFiftyFifty : null,
            icon: const Icon(Icons.exposure_minus_2),
            label: const Text('50/50'),
          ),
        ),
        SizedBox(width: spacing.md),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: vm.canSkip ? vm.skip : null,
            icon: const Icon(Icons.skip_next),
            label: const Text('Skip'),
          ),
        ),
      ],
    );
  }
}

class _EmptyMatch extends StatelessWidget {
  const _EmptyMatch();

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: Text(
          'No questions found for this match.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}
