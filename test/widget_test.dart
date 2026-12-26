import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:game_vault/main.dart';
import 'package:game_vault/services/game_store.dart';
import 'package:game_vault/widgets/game_cover.dart';

import 'package:game_vault/models/game.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Game> games;
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'onboardingComplete': true});
    final store = GameStore(await SharedPreferences.getInstance());
    games = await store.loadGames();
  });
  test('Every Steam game has a bundled JPEG cover and banner', () async {
    expect(games.map((game) => game.steamId).toSet().length, games.length);
    for (final game in games) {
      for (final image in ['library_600x900', 'library_hero']) {
        final bytes = await rootBundle.load(
          'assets/covers/${game.steamId}_$image.jpg',
        );
        expect(bytes.getUint16(0), 0xffd8);
      }
    }
  });
  Future<void> openProfile(WidgetTester tester, GameStore store) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(GameVault(store: store, games: games));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open profile'));
    await tester.pumpAndSettle();
  }

  testWidgets('Edit profile, validate, persist and cancel changes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      'onboardingComplete': true,
      'wishlist': <String>['Hades'],
    });
    final store = GameStore(await SharedPreferences.getInstance());
    await openProfile(tester, store);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, ' Alex Doe ');
    await tester.enterText(find.byType(TextFormField).last, '  ');
    final save = find.text('Save changes');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Enter a value'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, 'alex');
    await tester.tap(find.text('PC').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xbox').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Alex Doe'), findsOneWidget);
    expect(store.loadProfile().platform, 'Xbox');
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('AL'), findsOneWidget);
    await openProfile(tester, store);
    expect(find.text('alex'), findsOneWidget);
    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change avatar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rocket'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.rocket_launch), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('AL'), findsOneWidget);
    expect(store.loadProfile().avatar, 'Initials');
  });

  testWidgets('Settings preserve library and wishlist when clearing history', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'onboardingComplete': true,
      'wishlist': <String>['Hades'],
      'recentSearches': <String>['Portal'],
      'status.Hades': 'Completed',
    });
    final store = GameStore(await SharedPreferences.getInstance());
    await openProfile(tester, store);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    for (final text in [
      'Dark mode',
      'Use system theme',
      'Use system theme',
      'Show completed games',
      'Clear recent searches',
      'Cancel',
    ]) {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }
    expect(store.preferences.getStringList('recentSearches'), ['Portal']);
    await tester.tap(find.text('Clear recent searches'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(store.preferences.containsKey('recentSearches'), false);
    expect(store.loadWishlist(), ['Hades']);
    expect(store.preferences.getString('status.Hades'), 'Completed');
    await openProfile(tester, store);
    expect(
      Theme.of(tester.element(find.text('Edit profile'))).brightness,
      Brightness.light,
    );
    await tester.tap(find.text('My library'));
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsNothing);
    expect(find.text('Hades'), findsNothing);
    expect(find.text('Forza Horizon 5'), findsOneWidget);
  });

  testWidgets('Load bundled games and visit all five tabs', (tester) async {
    SharedPreferences.setMockInitialValues({'onboardingComplete': true});
    final store = GameStore(await SharedPreferences.getInstance());

    expect(games.length, 24);
    expect(games.map((game) => game.genre).toSet().length, 18);
    await tester.pumpWidget(GameVault(store: store, games: games));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    for (final name in ['Explore', 'Library', 'Profile', 'Wishlist', 'Home']) {
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
      expect(find.text(name == 'Home' ? 'GameVault' : name), findsWidgets);
    }
    expect(
      find.text('Uncharted: Legacy of Thieves Collection'),
      findsOneWidget,
    );
  });
  testWidgets('Save and remove a game across tabs and reload storage', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'onboardingComplete': true});
    final store = GameStore(await SharedPreferences.getInstance());
    await tester.pumpWidget(GameVault(store: store, games: games));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byTooltip('Save Uncharted: Legacy of Thieves Collection'),
    );
    await tester.pumpAndSettle();
    expect(store.loadWishlist(), ['Uncharted: Legacy of Thieves Collection']);
    await tester.tap(find.text('Wishlist'));
    await tester.pumpAndSettle();
    expect(
      find.text('Uncharted: Legacy of Thieves Collection'),
      findsOneWidget,
    );
    await tester.tap(
      find.byTooltip('Remove Uncharted: Legacy of Thieves Collection'),
    );
    await tester.pumpAndSettle();
    expect(store.loadWishlist(), isEmpty);
    expect(find.text('Uncharted: Legacy of Thieves Collection'), findsNothing);
  });
  for (final button in ['Skip', 'Get started']) {
    testWidgets('First launch via $button, then return straight to Home', (
      tester,
    ) async {
      tester.view.physicalSize = button == 'Skip'
          ? const Size(390, 844)
          : const Size(360, 580);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({
        'wishlist': <String>['Uncharted: Legacy of Thieves Collection'],
      });
      final store = GameStore(await SharedPreferences.getInstance());
      await tester.pumpWidget(GameVault(store: store, games: games));
      await tester.pump(const Duration(milliseconds: 1199));
      expect(find.text('Your games. Your vault.'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Get started'), findsOneWidget);
      await tester.ensureVisible(find.text(button));
      await tester.pumpAndSettle();
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      expect(find.text('Explore all'), findsOneWidget);
      expect(store.preferences.getBool('onboardingComplete'), true);
      expect(store.loadWishlist(), ['Uncharted: Legacy of Thieves Collection']);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(GameVault(store: store, games: games));
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();
      expect(find.text('Get started'), findsNothing);
      expect(find.text('Explore all'), findsOneWidget);
    });
  }
  testWidgets('Search, save a result and manage recent searches', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'onboardingComplete': true,
      'recentSearches': <String>['Forza', 'Sub', 'Hades'],
    });
    final store = GameStore(await SharedPreferences.getInstance());
    await tester.pumpWidget(GameVault(store: store, games: games));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'missing');
    await tester.pumpAndSettle();
    expect(find.text('No games match your search.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), ' thieves ');
    await tester.pumpAndSettle();
    expect(find.text('1 result'), findsOneWidget);
    await tester.tap(find.text('Uncharted: Legacy of Thieves Collection'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add to wishlist'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from wishlist'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(store.loadWishlist(), ['Uncharted: Legacy of Thieves Collection']);
    expect(store.preferences.getStringList('recentSearches'), [
      'thieves',
      'Forza',
      'Sub',
    ]);
    await tester.tap(find.byTooltip('Remove thieves'));
    await tester.pumpAndSettle();
    expect(store.preferences.getStringList('recentSearches'), ['Forza', 'Sub']);
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(find.text('Recent searches'), findsNothing);
    await tester.tap(find.byTooltip('Return to Explore'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Categories'), findsOneWidget);
  });

  testWidgets('Browse categories, view details and go back through Search', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'onboardingComplete': true});
    final store = GameStore(await SharedPreferences.getInstance());
    await tester.pumpWidget(GameVault(store: store, games: games));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Categories'));
    await tester.pumpAndSettle();
    for (final genre in games.map((game) => game.genre).toSet()) {
      await tester.scrollUntilVisible(find.text(genre), 80);
      await tester.pumpAndSettle();
      expect(find.text(genre).hitTestable(), findsOneWidget, reason: genre);
    }
    await tester.tap(find.text('Rhythm'));
    await tester.pumpAndSettle();
    expect(find.text('Hi-Fi RUSH'), findsOneWidget);
    await tester.tap(find.text('Hi-Fi RUSH'));
    await tester.pumpAndSettle();
    expect(find.text('Game details'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Puzzle'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Puzzle')).dy,
      lessThan(tester.getTopLeft(find.text('Action')).dy),
    );
    await tester.tap(find.text('Puzzle'));
    await tester.pumpAndSettle();
    expect(find.text('Portal 2'), findsOneWidget);
    expect(find.text('Portal'), findsOneWidget);
    await tester.tap(find.text('Portal 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add to wishlist'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from wishlist'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Browse by genre'), findsOneWidget);
    await tester.tap(find.text('Wishlist'));
    await tester.pumpAndSettle();
    expect(find.text('Portal 2'), findsOneWidget);
  });

  testWidgets('Browse and search the expanded catalog across screen sizes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'onboardingComplete': true});
    final store = GameStore(await SharedPreferences.getInstance());
    await tester.pumpWidget(GameVault(store: store, games: games));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    await tester.tap(find.text(games.first.name));
    await tester.pumpAndSettle();
    expect(find.text('Game details'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Control Ultimate Edition')).dy,
      greaterThan(tester.getTopLeft(find.text('Hades')).dy),
    );
    tester.view.physicalSize = const Size(1366, 768);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Control Ultimate Edition')).dy,
      tester.getTopLeft(find.text('Hades')).dy,
    );
    for (final game in games.skip(12)) {
      await tester.enterText(find.byType(TextField), game.name);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(GameCard, game.name), findsOneWidget);
    }
    await tester.enterText(find.byType(TextField), 'subnautica');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    expect(find.text('2 results'), findsOneWidget);
    await tester.tap(find.text('Subnautica: Below Zero'));
    await tester.pumpAndSettle();
    expect(find.text('Subnautica: Below Zero'), findsOneWidget);
    expect(store.preferences.getStringList('recentSearches'), ['subnautica']);
    await tester.pageBack();
    await tester.pumpAndSettle();
    for (final game in games.skip(12)) {
      await tester.enterText(find.byType(TextField), game.name);
      await tester.pumpAndSettle();
      expect(find.text('1 result'), findsOneWidget, reason: game.name);
    }
  });

  testWidgets('Explore, combine filters, view details and save a game', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'onboardingComplete': true});
    final store = GameStore(await SharedPreferences.getInstance());
    await tester.pumpWidget(GameVault(store: store, games: games));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore all'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch'));
    await tester.pumpAndSettle();
    expect(find.text('Control Ultimate Edition'), findsOneWidget);
    expect(find.text('Forza Horizon 5'), findsNothing);
    await tester.tap(find.text('Xbox'));
    await tester.pumpAndSettle();
    expect(find.text('Uncharted: Legacy of Thieves Collection'), findsNothing);
    expect(find.text('Hades'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Thieves');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Filter genre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Action').last);
    await tester.pumpAndSettle();
    expect(find.text('Uncharted: Legacy of Thieves Collection'), findsNothing);
    await tester.tap(find.text('Hades'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add to wishlist'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from wishlist'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(store.loadWishlist(), ['Hades']);
    await tester.tap(find.text('Wishlist').last);
    await tester.pumpAndSettle();
    expect(find.text('Hades'), findsOneWidget);
  });

  testWidgets('Compare both columns, open details and sync wishlist', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'onboardingComplete': true});
    final store = GameStore(await SharedPreferences.getInstance());
    await tester.pumpWidget(GameVault(store: store, games: games));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('View game'));
    await tester.pumpAndSettle();
    expect(find.text(games.first.description), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Compare games'), 150);
    await tester.tap(find.text('Compare games'));
    await tester.pumpAndSettle();
    expect(find.text('Hades'), findsOneWidget);
    expect(find.text('~24 hours'), findsOneWidget);
    await tester.tap(find.text('Change').last);
    await tester.pumpAndSettle();
    expect(find.text('Choose a game'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'uncharted');
    await tester.pumpAndSettle();
    expect(find.text('No matching games'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '  RUSH ');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hi-Fi RUSH'));
    await tester.pumpAndSettle();
    expect(find.text('~11 hours'), findsOneWidget);
    expect(find.text('Hades'), findsNothing);
    await tester.tap(find.text('Uncharted: Legacy of Thieves Collection'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add to wishlist'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text(games.first.name), findsOneWidget);
    expect(find.text('Hi-Fi RUSH'), findsOneWidget);
    await tester.tap(find.text('Change').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'celeste');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Celeste'));
    await tester.pumpAndSettle();
    expect(find.text('Celeste'), findsOneWidget);
    expect(find.text('Hi-Fi RUSH'), findsOneWidget);
    expect(find.text('~8 hours'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Done'), 150);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from wishlist'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      find.byTooltip('Remove Uncharted: Legacy of Thieves Collection'),
      findsOneWidget,
    );
  });

  testWidgets('Wishlist sorts real games and preserves retired records', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'onboardingComplete': true,
      'wishlist': <String>['Retired title', 'Hades', 'Subnautica'],
    });
    final store = GameStore(await SharedPreferences.getInstance());
    await tester.pumpWidget(GameVault(store: store, games: games));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wishlist'));
    await tester.pumpAndSettle();
    expect(find.text('2 saved games'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Subnautica')).dy,
      lessThan(tester.getTopLeft(find.text('Hades')).dy),
    );
    await tester.tap(find.byTooltip('Sort wishlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Highest rated'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Hades')).dy,
      lessThan(tester.getTopLeft(find.text('Subnautica')).dy),
    );
    await tester.tap(find.byTooltip('Remove Hades'));
    await tester.pumpAndSettle();
    expect(find.text('1 saved game'), findsOneWidget);
    expect(store.loadWishlist(), ['Retired title', 'Subnautica']);
    await tester.tap(find.text('Explore more games'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Categories'), findsOneWidget);
  });

  testWidgets('Library filter follows edits and opens search', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'onboardingComplete': true});
    final store = GameStore(await SharedPreferences.getInstance());
    await tester.pumpWidget(GameVault(store: store, games: games));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Planned'));
    await tester.pumpAndSettle();
    expect(find.text('Forza Horizon 5'), findsNothing);
    await tester.tap(find.byTooltip('Update Hades'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Playing'));
    await tester.pumpAndSettle();
    expect(find.text('No games marked Planned.'), findsOneWidget);
    expect(store.preferences.getString('status.Hades'), 'Playing');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Playing'));
    await tester.pumpAndSettle();
    expect(find.text('Hades'), findsOneWidget);
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Browse by genre'), findsOneWidget);
  });

  testWidgets('Library status survives restart and can be removed', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'onboardingComplete': true});
    final store = GameStore(await SharedPreferences.getInstance());
    for (final action in ['Completed', 'Remove from library', 'Planned']) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(GameVault(store: store, games: games));
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('View game'));
      await tester.pumpAndSettle();
      final button = action == 'Planned'
          ? find.text('Add to library')
          : find.textContaining('Update status');
      await tester.scrollUntilVisible(button, 200);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
      expect(
        store.preferences.getString(
          'status.Uncharted: Legacy of Thieves Collection',
        ),
        action == 'Remove from library' ? '' : action,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();
      expect(
        find.text('Uncharted: Legacy of Thieves Collection'),
        action == 'Remove from library' ? findsNothing : findsOneWidget,
      );
    }
  });
}
