class Game {
  final String name, genre;
  final String description, initialStatus;
  final int steamId, year, hours, positive;
  final double coverY;
  String get rating => ((positive / 2).round() / 10).toStringAsFixed(1);
  final int color;
  final List<String> platforms;
  Game.fromJson(Map<String, dynamic> json)
    : platforms = List<String>.from(json['platforms'] ?? []),
      name = json['name'],
      description = json['description'],
      initialStatus = json['status'],
      year = json['year'],
      hours = json['hours'],
      genre = json['genre'],
      steamId = json['steamId'],
      coverY = (json['coverY'] as num?)?.toDouble() ?? -1.0,
      positive = json['positive'],
      color = int.parse("FF${json['color']}", radix: 16);
}
