class Game {
  final String name, genre;
  final double rating;
  final int color;
  Game.fromJson(Map<String, dynamic> json)
    : name = json['name'],
      genre = json['genre'],
      rating = json['rating'],
      color = int.parse("FF${json['color']}", radix: 16);
}
