import 'package:material_ui/material_ui.dart';

import '../services/game_store.dart';
import '../models/game.dart';
import '../models/profile.dart';
import '../widgets/profile_avatar.dart';
import 'edit_profile_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'categories_screen.dart';
import 'compare_screen.dart';
import 'game_details_screen.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'search_screen.dart';
import 'library_screen.dart';
import 'wishlist_screen.dart';

class MainScreen extends StatefulWidget {
  final GameStore store;
  final List<Game> games;
  final VoidCallback onThemeChanged;
  const MainScreen({
    super.key,
    required this.store,
    required this.games,
    required this.onThemeChanged,
  });
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tab = 0;
  late Profile profile = widget.store.loadProfile();

  Future<void> editProfile() async {
    final edited = await Navigator.push<Profile>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            EditProfileScreen(profile: profile, store: widget.store),
      ),
    );
    if (mounted && edited != null) setState(() => profile = edited);
  }

  void changeTab(int index) {
    Navigator.popUntil(context, (route) => route.isFirst);
    setState(() => tab = index);
  }

  void openSearch([String query = '']) {
    openPage(
      'Search',
      SearchScreen(
        initialQuery: query,
        games: widget.games,
        store: widget.store,
        onOpen: openGame,
        onExplore: () => changeTab(1),
        onGenre: (genre) => openCategories(genre),
      ),
    );
  }

  void openCategories([String? firstGenre]) {
    openPage(
      'Categories',
      CategoriesScreen(
        games: widget.games,
        firstGenre: firstGenre,
        onOpen: openGame,
      ),
      actions: [searchButton()],
    );
  }

  IconButton searchButton() => IconButton(
    tooltip: 'Search',
    onPressed: openSearch,
    icon: const Icon(Icons.search),
  );

  void openPage(
    String title,
    Widget body, {
    List<Widget>? actions,
    int selectedTab = 1,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(
            centerTitle: false,
            titleSpacing: 0,
            title: Text(
              title,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            actions: actions,
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 660),
              child: body,
            ),
          ),
          bottomNavigationBar: navigationBar(selectedTab),
        ),
      ),
    );
  }

  late final statuses = {
    for (final game in widget.games)
      game.name:
          widget.store.preferences.getString('status.${game.name}') ??
          game.initialStatus,
  };

  Future<void> updateStatus(Game game, String status) async {
    try {
      final ok = await widget.store.preferences.setString(
        'status.${game.name}',
        status,
      );
      if (!ok) throw StateError('Save failed');
      if (mounted) setState(() => statuses[game.name] = status);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save library status. Try again.'),
          ),
        );
      }
    }
  }

  void openGame(Game game) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (page, refresh) => GameDetailsScreen(
            game: game,
            saved: wishlist.contains(game.name),
            status: statuses[game.name]!,
            onSave: () async {
              await toggle(game.name);
              if (page.mounted) refresh(() {});
            },
            onStatus: (status) async {
              await updateStatus(game, status);
              if (page.mounted) refresh(() {});
            },
            onCompare: () async {
              await Navigator.push(
                page,
                MaterialPageRoute<void>(
                  builder: (_) => CompareScreen(
                    games: widget.games,
                    game: game,
                    onOpen: openGame,
                  ),
                ),
              );
              if (page.mounted) refresh(() {});
            },
          ),
        ),
      ),
    );
  }

  late List<String> wishlist = widget.store.loadWishlist();
  static const labels = ['Home', 'Explore', 'Wishlist', 'Library', 'Profile'];
  static const icons = [
    Icons.home,
    Icons.explore,
    Icons.favorite,
    Icons.library_books,
    Icons.person,
  ];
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

  String wishlistOrder = 'Recently saved';

  @override
  Widget build(BuildContext context) {
    final games = widget.games;
    final savedGames = games
        .where((game) => wishlist.contains(game.name))
        .toList();
    if (wishlistOrder == 'Title') {
      savedGames.sort((a, b) => a.name.compareTo(b.name));
    } else if (wishlistOrder == 'Highest rated') {
      savedGames.sort((a, b) => b.positive.compareTo(a.positive));
    } else {
      savedGames.sort(
        (a, b) => wishlist.indexOf(b.name).compareTo(wishlist.indexOf(a.name)),
      );
    }
    final playing = games.where((game) => statuses[game.name] == 'Playing');
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(
          tab == 0
              ? 'GameVault'
              : tab == 3
              ? 'My library'
              : labels[tab],
          style: TextStyle(
            fontSize: tab == 0 ? 24 : 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (tab == 4)
            IconButton(
              tooltip: 'Settings',
              onPressed: () => openPage(
                'Settings',
                SettingsScreen(
                  store: widget.store,
                  onThemeChanged: widget.onThemeChanged,
                ),
                selectedTab: 4,
              ),
              icon: const Icon(Icons.settings),
            ),
          if (tab == 2)
            PopupMenuButton<String>(
              tooltip: 'Sort wishlist',
              icon: const Icon(Icons.tune),
              initialValue: wishlistOrder,
              onSelected: (value) => setState(() => wishlistOrder = value),
              itemBuilder: (_) => [
                for (final order in [
                  'Recently saved',
                  'Title',
                  'Highest rated',
                ])
                  PopupMenuItem(value: order, child: Text(order)),
              ],
            ),
          if (tab == 3) searchButton(),
          if (tab == 1)
            IconButton(
              tooltip: 'Categories',
              onPressed: openCategories,
              icon: const Icon(Icons.apps),
            ),
          if (tab == 0) ...[
            searchButton(),
            IconButton(
              tooltip: 'Open profile',
              onPressed: () => changeTab(4),
              icon: ProfileAvatar(profile.username, profile.avatar, radius: 17),
            ),
          ],
        ],
        leading: tab == 0
            ? Icon(
                Icons.games_rounded,
                color: Theme.of(context).colorScheme.primary,
              )
            : null,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 660),
          child: tab == 0
              ? HomeScreen(
                  games: games,
                  playing: playing.lastOrNull,
                  saved: wishlist.contains(games.first.name),
                  onSave: () => toggle(games.first.name),
                  onLibrary: () => changeTab(3),
                  onExplore: () => changeTab(1),
                  onOpen: openGame,
                )
              : tab == 1
              ? ExploreScreen(
                  games: games,
                  onOpen: openGame,
                  onSearch: openSearch,
                )
              : tab == 2
              ? WishlistScreen(
                  games: savedGames,
                  onOpen: openGame,
                  onRemove: toggle,
                  onExplore: () => changeTab(1),
                )
              : tab == 3
              ? LibraryScreen(
                  games: games,
                  statuses: statuses,
                  showCompleted:
                      widget.store.preferences.getBool('showCompleted') ?? true,
                  onOpen: openGame,
                  onStatus: updateStatus,
                )
              : ProfileScreen(
                  profile: profile,
                  playing: playing.toList().reversed,
                  total: statuses.values
                      .where((value) => value.isNotEmpty)
                      .length,
                  completed: statuses.values
                      .where((value) => value == 'Completed')
                      .length,
                  saved: savedGames.length,
                  onEdit: editProfile,
                  onLibrary: () => changeTab(3),
                  onWishlist: () => changeTab(2),
                  onOpen: openGame,
                ),
        ),
      ),
      bottomNavigationBar: navigationBar(tab),
    );
  }

  Widget navigationBar(int index) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      selectedFontSize: 12,
      unselectedFontSize: 12,
      currentIndex: index,
      onTap: changeTab,
      items: [
        for (int i = 0; i < labels.length; i++)
          BottomNavigationBarItem(icon: Icon(icons[i]), label: labels[i]),
      ],
    );
  }
}
