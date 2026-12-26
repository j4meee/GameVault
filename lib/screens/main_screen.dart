import 'package:material_ui/material_ui.dart';

import '../services/game_store.dart';
import '../models/game.dart';
import '../widgets/game_cover.dart';

class MainScreen extends StatefulWidget {
  final GameStore store;
  final List<Game> games;
  const MainScreen({super.key, required this.store, required this.games});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tab = 0;
  late List<String> wishlist = widget.store.loadWishlist();
  static const labels = ['Home', 'Explore', 'Wishlist', 'Library', 'Profile'];
  static const icons = [
    Icons.home,
    Icons.explore,
    Icons.favorite,
    Icons.library_books,
    Icons.person,
  ];
  static const purple = Color(0xFFAC92FF);
  bool saving = false;
  Future<void> toggle(String name) async {
    if (saving) return;
    saving = true;
    final next = List<String>.of(wishlist);
    if (!next.remove(name)) next.add(name);
    try {
      final ok = await widget.store.saveWishlist(next);
      if (!ok) throw StateError('Save failed');
      if (mounted) setState(() => wishlist = next);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save wishlist. Try again.')),
        );
      }
    } finally {
      saving = false;
    }
  }

  Widget gameRow(Game game) {
    final saved = wishlist.contains(game.name);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: Color(game.color),
        child: Icon(Icons.sports_esports, color: Colors.black),
      ),
      title: Text(game.name),
      subtitle: Text('${game.genre}  •  ★ ${game.rating}'),
      trailing: IconButton(
        tooltip: saved ? 'Remove ${game.name}' : 'Save ${game.name}',
        icon: Icon(
          saved ? Icons.favorite : Icons.favorite_border,
          color: purple,
        ),
        onPressed: () => toggle(game.name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final games = widget.games;
    final playing = games.where(
      (game) => game.name == 'Neon Apex' || game.name == 'Solar Drift',
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(tab == 0 ? 'GameVault' : labels[tab]),
        leading: Icon(icons[tab], color: purple),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (tab == 0) ...[
            SizedBox(height: 216, child: GameCover(games.first)),
            gameRow(games.first),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Popular games',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () => setState(() => tab = 1),
                  child: const Text('Explore all'),
                ),
              ],
            ),
            for (final game in games.skip(1).take(3)) gameRow(game),
          ],
          if (tab == 1)
            for (final game in games) gameRow(game),
          if (tab == 2) ...[
            if (wishlist.isEmpty)
              const Text('Tap a heart in Explore to save a game.'),
            for (final game in games)
              if (wishlist.contains(game.name)) gameRow(game),
          ],
          if (tab == 3) ...[
            const Text('Playing'),
            for (final game in playing) gameRow(game),
          ],
          if (tab == 4) ...[
            const Center(child: CircleAvatar(radius: 40, child: Text('J4'))),
            const SizedBox(height: 12),
            const Center(child: Text('J4me', style: TextStyle(fontSize: 26))),
            ListTile(
              title: const Text('Saved games'),
              trailing: Text(wishlist.length.toString()),
              onTap: () => setState(() => tab = 2),
            ),
          ],
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF151720),
        selectedItemColor: purple,
        unselectedItemColor: const Color(0xFFA6ABBD),
        currentIndex: tab,
        onTap: (index) => setState(() => tab = index),
        items: [
          for (int i = 0; i < labels.length; i++)
            BottomNavigationBarItem(icon: Icon(icons[i]), label: labels[i]),
        ],
      ),
    );
  }
}
