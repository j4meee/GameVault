import 'package:material_ui/material_ui.dart';

import '../models/game.dart';
import '../widgets/game_cover.dart';

class CompareScreen extends StatefulWidget {
  final List<Game> games;
  final Game game;
  final ValueChanged<Game> onOpen;

  const CompareScreen({
    super.key,
    required this.games,
    required this.game,
    required this.onOpen,
  });

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  late Game left = widget.games.first;
  late Game right = widget.game == left ? widget.games[1] : widget.game;

  Game nextGame(Game current, Game other) {
    final games = widget.games;
    int index = (games.indexOf(current) + 1) % games.length;
    if (games[index] == other) index = (index + 1) % games.length;
    return games[index];
  }

  Widget column(Game game, VoidCallback change) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => widget.onOpen(game),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(aspectRatio: 168 / 204, child: GameCover(game)),
                const SizedBox(height: 12),
                SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(18) * 2.6,
                  child: Text(
                    game.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      height: 1.3,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
              foregroundColor: Theme.of(context).colorScheme.primary,
            ),
            onPressed: change,
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  Widget row(String label, String first, String second) {
    const value = TextStyle(fontWeight: FontWeight.w600);
    return Container(
      constraints: const BoxConstraints(minHeight: 62),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xff2b2e39))),
      ),
      child: Row(
        children: [
          Expanded(child: Text(first, style: value)),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(second, textAlign: TextAlign.end, style: value),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        title: const Text(
          'Compare games',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    column(
                      left,
                      () => setState(() => left = nextGame(left, right)),
                    ),
                    const SizedBox(width: 14),
                    column(
                      right,
                      () => setState(() => right = nextGame(right, left)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                row('Genre', left.genre, right.genre),
                row(
                  'Platforms',
                  left.platforms.join(', '),
                  right.platforms.join(', '),
                ),
                row('Rating', '${left.rating} / 5', '${right.rating} / 5'),
                row(
                  'Release year',
                  left.year.toString(),
                  right.year.toString(),
                ),
                row(
                  'Est. play time',
                  '~${left.hours} hours',
                  '~${right.hours} hours',
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Done'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
