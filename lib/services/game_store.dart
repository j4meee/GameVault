import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/game.dart';
import '../models/profile.dart';

class GameStore {
  final SharedPreferences preferences;
  GameStore(this.preferences);

  Profile loadProfile() {
    final fields = preferences.getStringList('profile');
    if (fields == null || fields.length != 4) return const Profile();
    return Profile(
      name: fields[0],
      username: fields[1],
      platform: Profile.platforms.contains(fields[2]) ? fields[2] : 'PC',
      avatar: fields[3],
    );
  }

  Future<bool> saveProfile(Profile profile) => preferences.setStringList(
    'profile',
    [profile.name, profile.username, profile.platform, profile.avatar],
  );

  Future<List<Game>> loadGames() async {
    final data = await rootBundle.loadString('assets/data/games.json');
    final List items = jsonDecode(data);
    return items.map((item) => Game.fromJson(item)).toList();
  }

  List<String> loadWishlist() => preferences.getStringList('wishlist') ?? [];
  Future<bool> saveWishlist(List<String> names) =>
      preferences.setStringList('wishlist', names);
}
