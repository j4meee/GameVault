# GameVault

GameVault is a Flutter app for Android and Chrome. Browse **24 games across 18 genres**, compare two titles, save a wishlist and track what you’re playing. The app bundles its catalog and artwork, so browsing requires no account or game API.

Built for ICT section 3.1 · [Approved Figma design](https://www.figma.com/design/wONyieSzbUJ2mPg1vVcdri) · [Game data and artwork sources](assets/data/SOURCES.md)

## Run locally

Install Flutter with Dart 3.14 or a compatible later 3.x version, as specified in [pubspec.yaml](pubspec.yaml). Use Chrome for the web app or the Android SDK with an emulator or connected device for Android.

From the directory containing `pubspec.yaml`, check your setup and install dependencies.

```sh
flutter doctor
flutter pub get
```

### Chrome

```sh
flutter run -d chrome --web-port=8081
```

Use the same browser profile and port when checking saved data across sessions.

### Android

Start an emulator or connect a device with USB debugging enabled. Run `flutter devices`, then replace `DEVICE_ID` with the Android device ID from the list.

```sh
flutter devices
flutter run -d DEVICE_ID
```

To build an installable debug APK, run `flutter build apk --debug`. Flutter writes it to `build/app/outputs/flutter-apk/app-debug.apk`.

## Explore the 13 screens

| Screens | What you can do |
| --- | --- |
| Splash, Onboarding | Choose **Skip** or **Get started** on first launch. Future launches go straight from Splash to Home. |
| Home, Explore | Open a featured game, browse popular titles or combine title, platform and genre filters. |
| Search, Categories | Revisit recent searches or browse every game in a genre. |
| Game Details, Compare | Check platforms, ratings, release years and estimated play times side by side. |
| Wishlist, My Library | Sort saved games and mark games as Playing, Planned or Completed. |
| Profile, Edit Profile, Settings | Review collection totals, change your avatar and favorite platform, choose a theme or clear search history. |

**Try it.** In Explore, search for **Hades** and open its details. Tap the heart to save it to Wishlist. Select **Update status**, choose **Playing**, then open **My Library** to see the change.

## Data and storage

- [games.json](assets/data/games.json) contains the catalog and sample library statuses. [assets/covers/](assets/covers/) contains a cover and banner for each game.
- Ratings convert a snapshot of positive English Steam reviews to a five-star scale. Play times are main-story estimates. See the [source list](assets/data/SOURCES.md) for each title.
- `SharedPreferences` stores onboarding completion, profile edits, wishlist, library status changes, recent searches and settings locally. These do not sync across devices. Clearing app or browser site data resets them.

## Code guide

| Path | Responsibility |
| --- | --- |
| [lib/main.dart](lib/main.dart) | Loads the catalog and preferences, applies the theme and starts the app. |
| [lib/screens/main_screen.dart](lib/screens/main_screen.dart) | Manages the five tabs and collection updates with `setState`. Opens additional screens with `Navigator`. |
| [lib/screens/](lib/screens/) | Contains the individual screens and their interactions. |
| [lib/models/](lib/models/) | Defines game and profile data. |
| [lib/services/game_store.dart](lib/services/game_store.dart) | Reads the bundled JSON and handles profile and wishlist storage. |
| [lib/widgets/](lib/widgets/) | Provides reusable game cards, covers, rows and avatars. |

## Checks

```sh
flutter analyze
flutter test
```

The [test suite](test/widget_test.dart) checks bundled artwork, navigation, phone and desktop layouts, search, filters, comparisons, collection updates and profile settings. Tests use mock preferences to keep your saved data separate.

