import 'package:material_ui/material_ui.dart';

import '../models/game.dart';
import 'game_cover.dart';

class GameRow extends StatelessWidget {
  final Game game;
  final String subtitle;
  final Color? subtitleColor;
  final Widget trailing;
  final VoidCallback onTap;

  const GameRow({
    super.key,
    required this.game,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
    this.subtitleColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            SizedBox(width: 68, height: 86, child: GameCover(game)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color:
                          subtitleColor ??
                          Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xffffd377),
                        size: 16,
                      ),
                      Text(' ${game.rating}'),
                    ],
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
