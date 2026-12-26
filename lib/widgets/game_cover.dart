import 'package:material_ui/material_ui.dart';

import '../models/game.dart';

class GameCover extends StatelessWidget {
  final Game game;
  final bool showTitle;
  const GameCover(this.game, {super.key, this.showTitle = true});

  @override
  Widget build(BuildContext context) {
    final image = showTitle ? 'library_600x900' : 'library_hero';
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/covers/${game.steamId}_$image.jpg',
            fit: BoxFit.cover,
            alignment: showTitle ? Alignment(0, game.coverY) : Alignment.center,
            excludeFromSemantics: true,
          ),
          if (!showTitle)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xe6090b19)],
                  stops: [.25, 1],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class GameCard extends StatelessWidget {
  final Game game;
  final VoidCallback onOpen;
  final bool compact;
  const GameCard(
    this.game, {
    super.key,
    required this.onOpen,
    this.compact = false,
  });
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: compact ? 0.78 : .92,
            child: GameCover(game),
          ),
          const SizedBox(height: 8),
          Text(
            game.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: compact ? 14 : 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              if (!compact)
                Expanded(
                  child: Text(
                    game.genre,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ),
              const Icon(
                Icons.star_rounded,
                size: 17,
                color: Color(0xffffd377),
              ),
              const SizedBox(width: 3),
              Text(game.rating, style: const TextStyle(fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }
}
