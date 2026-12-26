import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:game_vault/main.dart';
import 'package:game_vault/services/game_store.dart';

import 'package:game_vault/models/game.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Game> games;
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    final store = GameStore(await SharedPreferences.getInstance());
    games = await store.loadGames();
  });
  testWidgets('Load bundled games and visit all five tabs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = GameStore(await SharedPreferences.getInstance());

    expect(games.length, 6);
    await tester.pumpWidget(GameVault(store: store, games: games));
    for (final name in ['Explore', 'Library', 'Profile', 'Wishlist', 'Home']) {
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
      expect(find.text(name == 'Home' ? 'GameVault' : name), findsWidgets);
    }
    expect(find.text('Solar Drift'), findsOneWidget);
  });
  testWidgets('Save and remove a game across tabs and reload storage', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final store = GameStore(await SharedPreferences.getInstance());
    await tester.pumpWidget(GameVault(store: store, games: games));
    await tester.tap(find.byTooltip('Save Solar Drift'));
    await tester.pumpAndSettle();
    expect(store.loadWishlist(), ['Solar Drift']);
    await tester.tap(find.text('Wishlist'));
    await tester.pumpAndSettle();
    expect(find.text('Solar Drift'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove Solar Drift'));
    await tester.pumpAndSettle();
    expect(store.loadWishlist(), isEmpty);
    expect(find.text('Solar Drift'), findsNothing);
  });
}
