import 'package:material_ui/material_ui.dart';

class ProfileAvatar extends StatelessWidget {
  static const icons = {
    'Controller': Icons.sports_esports,
    'Rocket': Icons.rocket_launch,
    'Star': Icons.star,
    'Headphones': Icons.headphones,
  };
  final String username, avatar;
  final double radius;
  const ProfileAvatar(
    this.username,
    this.avatar, {
    super.key,
    this.radius = 45,
  });

  @override
  Widget build(BuildContext context) {
    final icon = icons[avatar];
    final initials = username
        .trim()
        .characters
        .take(2)
        .toString()
        .toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xff382967),
      foregroundColor: const Color(0xffb49aff),
      child: icon == null
          ? FittedBox(
              child: Text(
                initials,
                style: TextStyle(
                  fontSize: radius * .8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : Icon(icon, size: radius, semanticLabel: avatar),
    );
  }
}
