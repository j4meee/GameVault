import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/game_store.dart';
import 'models/game.dart';
import 'screens/main_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = GameStore(await SharedPreferences.getInstance());
  final games = await store.loadGames();
  runApp(GameVault(store: store, games: games));
}

class GameVault extends StatelessWidget {
  final GameStore store;
  final List<Game> games;
  const GameVault({super.key, required this.store, required this.games});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GameVault',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D0F14),
        colorSchemeSeed: const Color(0xFFAC92FF),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0D0F14)),
      ),
      home: MainScreen(store: store, games: games),
    );
  }
}
