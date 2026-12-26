import 'package:material_ui/material_ui.dart';

import '../models/game.dart';
import '../services/game_store.dart';
import 'main_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  final GameStore store;
  final List<Game> games;
  final VoidCallback onThemeChanged;
  const SplashScreen({
    super.key,
    required this.store,
    required this.games,
    required this.onThemeChanged,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    openNextScreen();
  }

  Future<void> openNextScreen() async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    final seen =
        widget.store.preferences.getBool('onboardingComplete') ?? false;
    final next = seen
        ? MainScreen(
            store: widget.store,
            games: widget.games,
            onThemeChanged: widget.onThemeChanged,
          )
        : OnboardingScreen(
            store: widget.store,
            games: widget.games,
            onThemeChanged: widget.onThemeChanged,
          );
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => next));
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.games_rounded,
                      size: 94,
                      color: Color(0xFFAC92FF),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'GameVault',
                      style: TextStyle(
                        fontSize: 43,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Your games. Your vault.',
                      style: TextStyle(fontSize: 17, color: Color(0xFFA6ABBD)),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 44,
              child: SizedBox(
                width: 112,
                child: LinearProgressIndicator(
                  color: Color(0xFFAC92FF),
                  backgroundColor: Color(0xFF2B2E39),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
