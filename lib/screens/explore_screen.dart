import 'package:material_ui/material_ui.dart';

import '../models/game.dart';
import '../widgets/game_cover.dart';

class ExploreScreen extends StatefulWidget {
  final List<Game> games;
  final ValueChanged<Game> onOpen;
  final ValueChanged<String> onSearch;
  const ExploreScreen({
    super.key,
    required this.games,
    required this.onOpen,
    required this.onSearch,
  });
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String query = '';
  String platform = 'All';
  String genre = 'All';
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = widget.games.where((g) {
      final matches = g.name.toLowerCase().contains(query.trim().toLowerCase());
      return matches &&
          (platform == 'All' ||
              g.platforms.any(
                (p) => p == platform || p == '$platform (cloud)',
              )) &&
          (genre == 'All' || genre == g.genre);
    }).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        TextField(
          controller: search,
          onChanged: (s) => setState(() => query = s),
          decoration: InputDecoration(
            filled: true,
            hintText: 'Search games',
            prefixIcon: IconButton(
              tooltip: 'Search',
              onPressed: () => widget.onSearch(query),
              icon: const Icon(Icons.search),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            suffixIcon: PopupMenuButton<String>(
              tooltip: 'Filter genre',
              icon: Icon(
                Icons.tune,
                color: Theme.of(context).colorScheme.primary,
              ),
              onSelected: (s) => setState(() => genre = s),
              itemBuilder: (_) => [
                for (final g in {
                  'All',
                  ...widget.games.map((game) => game.genre),
                })
                  PopupMenuItem(value: g, child: Text(g)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 7,
          runSpacing: 4,
          children: [
            for (final p in ['All', 'PC', 'PS5', 'Xbox', 'Switch'])
              ChoiceChip(
                showCheckmark: false,
                shape: const StadiumBorder(),
                side: BorderSide.none,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                label: Text(
                  p,
                  style: TextStyle(
                    color: platform == p
                        ? Colors.white
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                selected: platform == p,
                selectedColor: const Color(0xff7751e8),
                onSelected: (_) => setState(() => platform = p),
              ),
            if (genre != 'All')
              InputChip(
                label: Text(genre),
                onDeleted: () => setState(() => genre = 'All'),
              ),
          ],
        ),
        const SizedBox(height: 18),
        if (results.isEmpty) ...[
          const Text(
            'No games match your search.',
            textAlign: TextAlign.center,
          ),
          TextButton(
            onPressed: () {
              search.clear();
              setState(() {
                query = '';
                platform = 'All';
                genre = 'All';
              });
            },
            child: const Text('Clear filters'),
          ),
        ],
        LayoutBuilder(
          builder: (context, size) {
            final columns = size.maxWidth >= 500
                ? 3
                : size.maxWidth >= 250
                ? 2
                : 1;
            final width = (size.maxWidth - (columns - 1) * 14) / columns;
            return Wrap(
              spacing: 14,
              runSpacing: 22,
              children: [
                for (final g in results)
                  SizedBox(
                    width: width,
                    child: GameCard(g, onOpen: () => widget.onOpen(g)),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
