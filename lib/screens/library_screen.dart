import 'package:material_ui/material_ui.dart';

import '../models/game.dart';
import '../widgets/game_row.dart';
import 'game_details_screen.dart';

class LibraryScreen extends StatefulWidget {
  final List<Game> games;
  final Map<String, String> statuses;
  final bool showCompleted;
  final ValueChanged<Game> onOpen;
  final void Function(Game, String) onStatus;

  const LibraryScreen({
    super.key,
    required this.games,
    required this.statuses,
    required this.showCompleted,
    required this.onOpen,
    required this.onStatus,
  });

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String filter = 'All';

  @override
  Widget build(BuildContext context) {
    final visibleStatuses = GameDetailsScreen.statuses.where(
      (status) => widget.showCompleted || status != 'Completed',
    );
    final games = [
      for (final status in visibleStatuses)
        if (filter == 'All' || filter == status)
          for (final game in widget.games)
            if (widget.statuses[game.name] == status) game,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final status in ['All', ...visibleStatuses])
              ChoiceChip(
                label: Text(
                  status,
                  style: TextStyle(
                    fontSize: 13,
                    color: filter == status
                        ? Colors.white
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                selected: filter == status,
                onSelected: (_) => setState(() => filter = status),
                showCheckmark: false,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
                selectedColor: const Color(0xff7751e8),
                shape: const StadiumBorder(),
                side: BorderSide.none,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (games.isEmpty)
          Text(
            filter == 'All'
                ? 'Add a game from its details page.'
                : 'No games marked $filter.',
          ),
        for (final game in games) libraryRow(game),
      ],
    );
  }

  Widget libraryRow(Game game) {
    final status = widget.statuses[game.name]!;
    return GameRow(
      game: game,
      subtitle: status,
      subtitleColor: status == 'Playing'
          ? (Theme.of(context).brightness == Brightness.dark
                ? const Color(0xff63e5b4)
                : const Color(0xff006b4a))
          : status == 'Planned'
          ? Theme.of(context).colorScheme.primary
          : Theme.of(context).colorScheme.onSurfaceVariant,
      onTap: () => widget.onOpen(game),
      trailing: IconButton(
        tooltip: 'Update ${game.name}',
        icon: const Icon(Icons.more_vert, color: Color(0xffa6abbd)),
        onPressed: () => GameDetailsScreen.chooseStatus(
          context,
          status,
          (value) => widget.onStatus(game, value),
        ),
      ),
    );
  }
}
