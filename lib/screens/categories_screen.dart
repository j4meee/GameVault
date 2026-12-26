import 'package:material_ui/material_ui.dart';

import '../models/game.dart';
import '../widgets/game_cover.dart';
import '../widgets/game_row.dart';

class CategoriesScreen extends StatelessWidget {
  final List<Game> games;
  final String? firstGenre;
  final ValueChanged<Game> onOpen;

  const CategoriesScreen({
    super.key,
    required this.games,
    required this.onOpen,
    this.firstGenre,
  });

  @override
  Widget build(BuildContext context) {
    final genres = {?firstGenre, for (final game in games) game.genre};
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      children: [
        Text(
          'Choose a genre to explore.',
          style: TextStyle(
            fontSize: 15,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 28),
        for (final genre in genres)
          category(context, games.firstWhere((game) => game.genre == genre)),
      ],
    );
  }

  Future<void> chooseGame(BuildContext context, String genre) async {
    final choice = await showModalBottomSheet<Game>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            Text(genre, style: Theme.of(sheet).textTheme.titleLarge),
            for (final game in games)
              if (game.genre == genre)
                GameRow(
                  game: game,
                  subtitle: game.platforms.join(', '),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pop(sheet, game),
                ),
          ],
        ),
      ),
    );
    if (choice != null && context.mounted) onOpen(choice);
  }

  Widget category(BuildContext context, Game game) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => chooseGame(context, game.genre),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 9, 16, 9),
            child: Row(
              children: [
                SizedBox(width: 57, height: 67, child: GameCover(game)),
                const SizedBox(width: 17),
                Expanded(
                  child: Text(
                    game.genre,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: Color(game.color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
