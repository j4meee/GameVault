import 'package:material_ui/material_ui.dart';

import '../models/game.dart';

class GameCover extends StatelessWidget {
  final Game game;
  const GameCover(this.game, {super.key});
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 1.25,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(game.color), const Color(0xFF291637)],
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const FractionallySizedBox(
                heightFactor: 0.76,
                widthFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0x88FFF4D5),
                  ),
                ),
              ),
              for (int i = 0; i < 8; i++)
                Align(
                  alignment: Alignment(0, -0.18 + i * .16),
                  child: Container(
                    height: 1 + i * .8,
                    color: const Color(0x99221835),
                  ),
                ),
              Align(
                alignment: const Alignment(0, 0.65),
                child: Text(
                  game.name.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    shadows: [Shadow(blurRadius: 8, color: Colors.black)],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
