import 'package:material_ui/material_ui.dart';

import '../models/game.dart';
import '../widgets/game_cover.dart';

class HomeScreen extends StatelessWidget {
  final List<Game> games;
  final Game? playing;
  final bool saved;
  final VoidCallback onSave, onExplore, onLibrary;
  final ValueChanged<Game> onOpen;
  const HomeScreen({
    super.key,
    required this.games,
    required this.playing,
    required this.saved,
    required this.onSave,
    required this.onExplore,
    required this.onLibrary,
    required this.onOpen,
  });

  Widget heading(String title, String link, VoidCallback action) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        TextButton(onPressed: action, child: Text(link)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final featured = games.first;
    final current = playing;
    final popular = games.skip(1).take(3).toList();
    return ListView(
      key: const PageStorageKey('home'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        InkWell(
          onTap: () => onOpen(featured),
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Positioned.fill(child: GameCover(featured, showTitle: false)),
              Positioned(
                top: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xff0d0f14),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: const Text(
                    "EDITOR'S PICK",
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: .6,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton.filled(
                  tooltip: saved
                      ? 'Remove ${featured.name}'
                      : 'Save ${featured.name}',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: onSave,
                  icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
                ),
              ),
              Container(
                constraints: const BoxConstraints(minHeight: 246),
                padding: const EdgeInsets.fromLTRB(16, 76, 16, 18),
                alignment: Alignment.bottomCenter,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            featured.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                              color: Colors.white,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${featured.genre}   /   ${featured.platforms.join(", ")}',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: () => onOpen(featured),
                      tooltip: 'View game',
                      icon: const Icon(Icons.arrow_forward),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        heading('Popular games', 'Explore all', onExplore),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < popular.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(
                child: GameCard(
                  popular[i],
                  compact: true,
                  onOpen: () => onOpen(popular[i]),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        heading('Your library', 'View all', onLibrary),
        if (current == null)
          const Text('No games currently playing.')
        else
          ListTile(
            tileColor: Theme.of(context).colorScheme.surfaceContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            leading: SizedBox(width: 46, height: 54, child: GameCover(current)),
            title: Text(current.name),
            subtitle: Text(
              'Playing',
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xff63e5b4)
                    : const Color(0xff006b4a),
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onOpen(current),
          ),
      ],
    );
  }
}
