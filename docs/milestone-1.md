# Quiz Arena — Milestone 1 guide

Read this before you edit the app. Milestone 1 is the Dart layout only: every screen, light and dark Material 3 themes, and a phone layout plus a tablet or landscape layout. Sample data is enough. Dio, Firebase, and SQLite come in Milestone 2.

The shell is already in the project. Branch from it. Do not restyle `lib/core`.

## Run the app

```powershell
flutter pub get
flutter run
```

The first screen is a temporary splash with a link to every route. Use it to open your screen. Auth deletes that link list when the real splash is built.

Windows needs Developer Mode so Flutter can create plugin symlinks. If `flutter pub get` asks for it, turn on Developer Mode in Windows settings, then run `flutter pub get` again.

Screenshots for the PDF can be taken from an Android emulator or from the Windows desktop window. The course still requires the final app to run on the Android emulator.

## Who edits what

One branch per person. Commit on that branch across several days. The statement of work and the demo both follow these folders.

| Role | Branch | You may edit | You replace these views |
| --- | --- | --- | --- |
| Shell | `ms1/shell` | `lib/core/**`, `lib/main.dart`, `lib/app.dart` | Done for Milestone 1 |
| Auth | `ms1/auth` | `lib/features/splash/**`, `lib/features/auth/**` | Splash, login, register, password recovery |
| Home | `ms1/home-setup` | `lib/features/home/**`, `lib/features/game_setup/**` | Home, game setup |
| Question | `ms1/question` | `lib/features/question/**` | Question, and the match session other screens call |
| Results | `ms1/results-packs` | `lib/features/results/**`, `lib/features/packs/**` | Results, question packs |
| Boards | `ms1/boards` | `lib/features/leaderboard/**` | Leaderboards, profile, settings, then the PDF |

A new route goes through Shell. Add the constant in `lib/core/routing/app_routes.dart` and the page in `lib/core/routing/app_router.dart`.

## Folder shape

Each feature grows three layers. The view folder is already there. Add the other two yourself.

```text
lib/features/home/
  view/home_view.dart
  view_model/home_view_model.dart
  repository/home_repository.dart
```

- The view draws widgets and reads the view-model.
- The view-model holds fields, the timer deadline, and anything that must survive rotation.
- The repository returns sample data. Milestone 2 swaps the sample data for the API and the database. Keep the view calling the view-model, and the view-model calling the repository.

```dart
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeViewModel(repository: HomeRepository()),
      child: const _HomeBody(),
    );
  }
}
```

Create the provider on the page, then put `ResponsiveLayout` under it. Both the phone body and the wide body call `context.watch<HomeViewModel>()`.

## Theme

`ThemeController` loads the saved choice before the first frame and exposes `setMode`. Light and dark `ThemeData` live in `AppTheme`. Spacing lives in `AppSpacing`.

Inside a widget, take values from the theme:

```dart
final spacing = AppSpacing.of(context);
final theme = Theme.of(context);

return Padding(
  padding: EdgeInsets.all(spacing.lg),
  child: Text('Daily challenge', style: theme.textTheme.titleMedium),
);
```

Color roles:

| Role | Use it for |
| --- | --- |
| `colorScheme.primary` | Main actions |
| `colorScheme.secondary` | Score, streak, highlights |
| `colorScheme.error` | A wrong answer |
| `colorScheme.surface` | The page |
| `colorScheme.surfaceContainerHighest` | Inputs and chips |
| `colorScheme.onSurface` | Text |

`FilledButton`, `TextField`, `Card`, and `AppBar` already pick up color and shape from `AppTheme`. Use them without passing `color`, `style`, or `shape`.

Spacing tokens: `xs` 4, `sm` 8, `md` 16, `lg` 24, `xl` 32, `xxl` 48.

Leave these out of feature widgets:

- `Color(0xFF...)` and `Colors.blue`
- a `TextStyle(...)` written in the widget
- a raw gap such as `EdgeInsets.all(16)` or `SizedBox(height: 12)`

Icons can be `Icon(Icons.mic)` with no color, so they follow `IconTheme`. Put a speaker action and a mic action on Home and on Question. The methods can be empty for now. Speech itself is a final-delivery feature.

Boards wires the settings control to the controller that is already above the app:

```dart
final controller = context.watch<ThemeController>();

SegmentedButton<ThemeMode>(
  segments: const [
    ButtonSegment(value: ThemeMode.system, label: Text('System')),
    ButtonSegment(value: ThemeMode.light, label: Text('Light')),
    ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
  ],
  selected: {controller.mode},
  onSelectionChanged: (selection) {
    controller.setMode(selection.first);
  },
);
```

After a choice, stop the app and launch it again. The same theme should return. That persistence is already implemented.

## Phone and wide layouts

`isWideLayout` is true when the window is landscape, or when the shortest side is at least 600 logical pixels. Phone portrait is the narrow layout. A phone turned sideways is the wide layout.

```dart
ResponsiveLayout(
  narrow: const AnswerColumn(),
  wide: const AnswerGrid(),
)
```

The question screen uses one column in the narrow layout and a 2×2 grid in the wide layout. Home, results, leaderboards, and packs also need a second arrangement. See the screen notes below.

Rotation drops state that lives inside only the narrow widget or only the wide widget, because those two widgets swap. Keep `TextEditingController`s and the match in the view-model that sits above `ResponsiveLayout`.

The Android activity already lists `orientation` and `screenSize` under `configChanges` in `android/app/src/main/AndroidManifest.xml`. Leave that list in place so a turn does not restart the activity.

## Question match session

Question owns this object and publishes it for Home and Results to call. Suggested file: `lib/features/question/model/match_session.dart`.

Fields the other screens need:

- question index
- score
- lifelines already used
- indexes hidden by 50/50
- a `DateTime` deadline for the current question
- the setup values Home collected: category, difficulty, question count, player names

Drive the countdown from the deadline. A ticker calls `notifyListeners` once a second. `initState` must not start the countdown from 20 again if a deadline is already set.

```dart
Duration get remaining {
  final left = deadline.difference(DateTime.now());
  return left.isNegative ? Duration.zero : left;
}
```

Cancel the ticker in `dispose`.

## What each screen shows

Use sample data from the repository.

| Screen | Narrow | Wide | Must still be there after rotation |
| --- | --- | --- | --- |
| Splash, login, register, recovery | Form in one column | Same form, limited width, centered | Every character the user typed |
| Home | Streak and daily challenge stacked, modes in a list | Streak beside the daily challenge, modes in a 2×2 grid | Selected mode |
| Game setup | Category, difficulty, count, then names | Category beside difficulty, names in two columns | Category, difficulty, count, all names |
| Question | Four answers in one column | Four answers in a 2×2 grid | Remaining time, score, index, lifelines, hidden options |
| Results | Score, then the review list | Score beside the review list | The finished match |
| Leaderboards | Tabs stacked full width | Ranks beside the accuracy chart | Selected tab and profile fields |
| Question packs | List, editor on the next route | List and editor side by side | Question text, four options, which option is correct |

Login needs a guest action that opens `AppRoutes.home`. Register, recovery, and login link to each other with `Navigator.pushNamed` and the constants in `AppRoutes`.

Setup collects a category from a fixed sample list, a difficulty, a question count from 5 to 50, and two to four player names.

Results shows the final score, and for each answer the chosen option, the correct option, and the time taken.

Leaderboards has five tabs: Global, Weekly, Challenges, History, Profile. Profile includes the theme control. Draw the accuracy chart with `colorScheme` colors.

Packs has a list, a create and edit form with four different options, one option marked correct, and a share button. The share button does not need a network call yet.

## Your PDF section

Each person adds a section for their screens. Boards pastes the sections into one Word file and exports the PDF for LMS. For every screen include:

1. The Dart of the view, the view-model, and the repository.
2. Screenshots in light and dark, and in phone portrait and landscape.
3. A component list, for example: `Scaffold`, `AppBar`, `TextFormField`, `FilledButton`, `ResponsiveLayout`.

Shell tags the merged commit `MS1` after that PDF matches the code.

## Git

```powershell
git checkout -b ms1/auth
```

Use your own branch name from the table. Commit the screen in small steps as it starts to work: the form, then the wide layout, then rotation. One commit at the end does not meet the course version-control rule.

Keep the shell files out of feature commits. If a theme token is missing, ask Shell to add it instead of hardcoding a color in the screen.

## Done

Your branch is ready to merge when:

- Your screens use `colorScheme`, `textTheme`, and `AppSpacing.of`.
- Phone portrait and landscape both look intentional.
- Rotating the device keeps typed text, and on the question screen keeps the countdown.
- Sample content is visible, so the screenshot is a real screen.
- Your PDF section is written.
- `flutter analyze` reports no issues in the files you touched.
