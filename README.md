# GameVault

Flutter Android starter for ICT section 3.1. Built with Flutter 3.50.1 and Dart 3.14.0.

Extract the archive into D:\ICT\GameVault. Open the folder containing pubspec.yaml in VS Code. Start an Android emulator, then run the following in the project terminal.

```powershell
flutter pub get
flutter test
flutter run
```

## Project structure

- lib/main.dart loads preferences and local game data before starting the app.
- lib/models/game.dart describes one game.
- lib/services/game_store.dart reads JSON and saves wishlist names with SharedPreferences.
- lib/screens/main_screen.dart handles tab selection and wishlist state with setState.
- lib/widgets/game_cover.dart renders a cover with Flutter widgets.
- assets/data/games.json contains six fictional games.
- test/widget_test.dart checks navigation and wishlist changes with mock preferences.

## Scope

This starter includes Home, Explore, Wishlist, Library and Profile. The playing list and profile are samples. Only wishlist changes are stored. The remaining eight screens and final visual styling are still pending.

[Approved Figma design](https://www.figma.com/design/wONyieSzbUJ2mPg1vVcdri)

