import 'package:flutter/material.dart';

/// The four ways to play, shown on the Home screen.
///
/// This is an "enhanced enum": every value carries its own title,
/// description and icon, so the screen can loop over `GameMode.values`.
enum GameMode {
  solo('Solo', 'Play alone and beat your best score', Icons.person),
  passAndPlay('Pass and play', '2 to 4 friends on one phone', Icons.groups),
  challenge('Challenge a friend', 'Send the same questions to a friend',
      Icons.sports_kabaddi),
  customPack('Custom pack', 'Play or build your own questions',
      Icons.library_books);

  const GameMode(this.title, this.description, this.icon);

  final String title;
  final String description;
  final IconData icon;
}
