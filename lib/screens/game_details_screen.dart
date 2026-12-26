import 'package:material_ui/material_ui.dart';

import '../models/game.dart';
import '../widgets/game_cover.dart';

class GameDetailsScreen extends StatelessWidget {
  static const statuses = ['Playing', 'Planned', 'Completed'];
  final Game game;
  final bool saved;
  final String status;
  final VoidCallback onSave, onCompare;
  final ValueChanged<String> onStatus;

  const GameDetailsScreen({
    super.key,
    required this.game,
    required this.saved,
    required this.status,
    required this.onSave,
    required this.onCompare,
    required this.onStatus,
  });

  static Future<void> chooseStatus(
    BuildContext context,
    String status,
    ValueChanged<String> onStatus,
  ) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final option in statuses)
              ListTile(
                title: Text(option),
                trailing: status == option ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(sheet, option),
              ),
            if (status.isNotEmpty)
              ListTile(
                title: const Text('Remove from library'),
                onTap: () => Navigator.pop(sheet, ''),
              ),
          ],
        ),
      ),
    );
    if (choice != null && choice != status && context.mounted) onStatus(choice);
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        title: const Text(
          'Game details',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: saved ? 'Remove from wishlist' : 'Add to wishlist',
            icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
            onPressed: onSave,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              children: [
                AspectRatio(
                  aspectRatio: 350 / 244,
                  child: GameCover(game, showTitle: false),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        game.name,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.star_rounded,
                      size: 17,
                      color: Color(0xffffd377),
                    ),
                    Text(' ${game.rating}'),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${game.genre}    /    Single player    /    ${game.year}',
                  style: TextStyle(color: muted),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final platform in game.platforms)
                      Chip(
                        label: Text(platform),
                        shape: const StadiumBorder(),
                        side: BorderSide.none,
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .surfaceContainer,
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'About this game',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                Text(
                  game.description,
                  style: TextStyle(fontSize: 16, height: 1.5, color: muted),
                ),
                const SizedBox(height: 12),
                Text(
                  'Steam • ${game.positive}% positive English reviews',
                  style: TextStyle(color: muted, fontSize: 13),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .surfaceContainer,
                    foregroundColor: Theme.of(context).colorScheme.onSurface,
                  ),
                  onPressed: onCompare,
                  child: const Text('Compare games'),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () => chooseStatus(context, status, onStatus),
                  child: Text(
                    status.isEmpty
                        ? 'Add to library'
                        : '$status  ·  Update status',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
