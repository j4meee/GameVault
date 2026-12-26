import 'package:material_ui/material_ui.dart';

import '../models/game.dart';
import '../services/game_store.dart';
import '../widgets/game_row.dart';

class SearchScreen extends StatefulWidget {
  final List<Game> games;
  final GameStore store;
  final String initialQuery;
  final ValueChanged<Game> onOpen;
  final ValueChanged<String> onGenre;
  final VoidCallback onExplore;

  const SearchScreen({
    super.key,
    required this.games,
    required this.store,
    required this.initialQuery,
    required this.onOpen,
    required this.onGenre,
    required this.onExplore,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const heading = TextStyle(fontSize: 20, fontWeight: FontWeight.bold);
  static const muted = Color(0xffa6abbd);
  late final search = TextEditingController(text: widget.initialQuery);
  String get query => search.text.trim();

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  List<String> get recent =>
      widget.store.preferences.getStringList('recentSearches') ?? [];

  Future<void> saveHistory(List<String> terms) async {
    try {
      final saved = await widget.store.preferences.setStringList(
        'recentSearches',
        terms,
      );
      if (!saved) throw StateError('Save failed');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save search history.')),
        );
      }
    }
    if (mounted) setState(() {});
  }

  void remember(String term) {
    if (term.isEmpty) return;
    final others = recent.where(
      (item) => item.toLowerCase() != term.toLowerCase(),
    );
    saveHistory([term, ...others.take(2)]);
  }

  List<Game> matches(String term) => widget.games
      .where((game) => game.name.toLowerCase().contains(term.toLowerCase()))
      .toList();

  Widget result(Game game) {
    return GameRow(
      game: game,
      subtitle: '${game.genre}   /   ${game.platforms.join(", ")}',
      trailing: const Icon(Icons.chevron_right, color: muted),
      onTap: () {
        remember(query);
        widget.onOpen(game);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = matches(query);
    final history = recent;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        TextField(
          autofocus: true,
          textInputAction: TextInputAction.search,
          controller: search,
          onChanged: (_) => setState(() {}),
          onSubmitted: (value) => remember(value.trim()),
          decoration: InputDecoration(
            filled: true,
            hintText: 'Search games',
            prefixIcon: const Icon(Icons.search, color: muted),
            suffixIcon: IconButton(
              tooltip: 'Return to Explore',
              onPressed: widget.onExplore,
              icon: const Icon(Icons.close, color: Color(0xffac92ff)),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        if (query.isNotEmpty) ...[
          const SizedBox(height: 28),
          Text(
            results.length == 1 ? '1 result' : '${results.length} results',
            style: heading,
          ),
          const SizedBox(height: 8),
          if (results.isEmpty) const Text('No games match your search.'),
          for (final game in results) result(game),
        ],
        if (history.isNotEmpty) ...[
          const SizedBox(height: 26),
          Row(
            children: [
              const Expanded(child: Text('Recent searches', style: heading)),
              TextButton(
                onPressed: () => saveHistory([]),
                child: const Text('Clear all'),
              ),
            ],
          ),
          for (final term in history)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.history, color: muted),
              title: Text(term, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () {
                final games = matches(term);
                if (games.length == 1) {
                  widget.onOpen(games.first);
                } else {
                  setState(() => search.text = term);
                }
              },
              trailing: IconButton(
                tooltip: 'Remove $term',
                icon: const Icon(Icons.close, color: muted, size: 18),
                onPressed: () => saveHistory(history..remove(term)),
              ),
            ),
        ],
        const SizedBox(height: 40),
        const Text('Browse by genre', style: heading),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          children: [
            for (final genre in ['Action', 'Adventure', 'Puzzle'])
              if (widget.games.any((game) => game.genre == genre))
                ActionChip(
                  label: Text(genre),
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainer,
                  shape: const StadiumBorder(),
                  side: BorderSide.none,
                  onPressed: () => widget.onGenre(genre),
                ),
          ],
        ),
      ],
    );
  }
}
