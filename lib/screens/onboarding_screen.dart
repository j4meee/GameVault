import 'package:material_ui/material_ui.dart';

import '../models/game.dart';
import '../services/game_store.dart';
import 'main_screen.dart';
import '../widgets/game_cover.dart';

class OnboardingScreen extends StatefulWidget {
  final GameStore store;
  final List<Game> games;
  final VoidCallback onThemeChanged;
  const OnboardingScreen({
    super.key,
    required this.store,
    required this.games,
    required this.onThemeChanged,
  });
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool saving = false;

  Future<void> finish() async {
    if (saving) return;
    setState(() => saving = true);
    bool saved;
    try {
      saved = await widget.store.preferences.setBool(
        'onboardingComplete',
        true,
      );
    } catch (_) {
      saved = false;
    }
    if (!mounted) return;
    if (!saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not save this choice. You may see this intro again.',
          ),
        ),
      );
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MainScreen(
          store: widget.store,
          games: widget.games,
          onThemeChanged: widget.onThemeChanged,
        ),
      ),
    );
  }

  Widget covers() {
    if (widget.games.length < 3) {
      return const Icon(
        Icons.games_rounded,
        size: 98,
        color: Color(0xFFAC92FF),
      );
    }
    return ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 350,
          height: 300,
          child: Stack(
            alignment: Alignment.center,
            children: [
              for (int i in [2, 1, 0])
                Align(
                  alignment: i == 0
                      ? Alignment.center
                      : i == 2
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: Container(
                    width: i == 0 ? 205 : 160,
                    height: i == 0 ? 290 : 215,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black54,
                          blurRadius: 22,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: GameCover(widget.games[i]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 390),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: saving ? null : finish,
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          color: Color(0xFFAC92FF),
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: (MediaQuery.sizeOf(context).height * .36).clamp(
                      130.0,
                      300.0,
                    ),
                    child: covers(),
                  ),
                  const SizedBox(height: 42),
                  const Text(
                    'Your games.\nYour vault.',
                    style: TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.bold,
                      height: 1.12,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Discover new games, save your favorites and keep track of what you play.',
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      color: Color(0xFFA6ABBD),
                    ),
                  ),
                  const SizedBox(height: 44),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF7751E8),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: saving ? null : finish,
                    child: const Text(
                      'Get started',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
