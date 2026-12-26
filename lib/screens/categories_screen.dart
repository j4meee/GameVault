import 'package:material_ui/material_ui.dart';

import '../models/game.dart';
import '../widgets/game_cover.dart';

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

  Widget category(BuildContext context, Game game) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onOpen(game),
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
