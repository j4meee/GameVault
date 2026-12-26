import 'package:material_ui/material_ui.dart';

import '../models/game.dart';
import '../widgets/game_row.dart';

class WishlistScreen extends StatelessWidget {
  final List<Game> games;
  final ValueChanged<Game> onOpen;
  final ValueChanged<String> onRemove;
  final VoidCallback onExplore;

  const WishlistScreen({
    super.key,
    required this.games,
    required this.onOpen,
    required this.onRemove,
    required this.onExplore,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      children: [
        Text(
          games.length == 1 ? '1 saved game' : '${games.length} saved games',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 20),
        if (games.isEmpty)
          const Text('Tap the heart on a game to save it here.'),
        for (final game in games)
          GameRow(
            game: game,
            subtitle: '${game.genre}   /   ${game.platforms.join(", ")}',
            onTap: () => onOpen(game),
            trailing: IconButton(
              tooltip: 'Remove ${game.name}',
              icon: const Icon(Icons.favorite, color: Color(0xffac92ff)),
              onPressed: () => onRemove(game.name),
            ),
          ),
        const SizedBox(height: 48),
        FilledButton(
          onPressed: onExplore,
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
            foregroundColor: Theme.of(context).colorScheme.onSurface,
          ),
          child: const Text('Explore more games'),
        ),
      ],
    );
  }
}
