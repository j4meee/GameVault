import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/game_store.dart';
import 'models/game.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = GameStore(await SharedPreferences.getInstance());
  final games = await store.loadGames();
  runApp(GameVault(store: store, games: games));
}

class GameVault extends StatefulWidget {
  final GameStore store;
  final List<Game> games;
  const GameVault({super.key, required this.store, required this.games});
  @override
  State<GameVault> createState() => _GameVaultState();
}

class _GameVaultState extends State<GameVault> {
  ThemeData appTheme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final background = dark ? const Color(0xff0d0f14) : const Color(0xfff6f6fc);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xffac92ff),
          brightness: brightness,
        ).copyWith(
          primary: dark ? const Color(0xffac92ff) : const Color(0xff5634ae),
          surfaceContainer: dark ? const Color(0xff1b1e28) : Colors.white,
          onSurfaceVariant: dark
              ? const Color(0xffa6abbd)
              : const Color(0xff54576a),
        );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(backgroundColor: background),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: dark ? const Color(0xff151720) : Colors.white,
        selectedItemColor: scheme.primary,
        unselectedItemColor: scheme.onSurfaceVariant,
      ),
      inputDecorationTheme: InputDecorationTheme(
        fillColor: scheme.surfaceContainer,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xff7751e8),
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 52),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = widget.store.preferences;
    final dark = prefs.getBool('darkMode') ?? true;
    final system = prefs.getBool('systemTheme') ?? false;
    return MaterialApp(
      title: 'GameVault',
      debugShowCheckedModeBanner: false,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      themeMode: system
          ? ThemeMode.system
          : dark
          ? ThemeMode.dark
          : ThemeMode.light,
      home: SplashScreen(
        store: widget.store,
        games: widget.games,
        onThemeChanged: () => setState(() {}),
      ),
    );
  }
}
