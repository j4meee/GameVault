import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/game.dart';

class GameStore {
  final SharedPreferences preferences;
  GameStore(this.preferences);
  Future<List<Game>> loadGames() async {
    final data = await rootBundle.loadString('assets/data/games.json');
    final List items = jsonDecode(data);
    return items.map((item) => Game.fromJson(item)).toList();
  }

  List<String> loadWishlist() => preferences.getStringList('wishlist') ?? [];
  Future<bool> saveWishlist(List<String> names) =>
      preferences.setStringList('wishlist', names);
}
