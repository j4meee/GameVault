import 'package:material_ui/material_ui.dart';

import '../models/game.dart';
import '../models/profile.dart';
import '../widgets/game_row.dart';
import '../widgets/profile_avatar.dart';

class ProfileScreen extends StatelessWidget {
  final Profile profile;
  final Iterable<Game> playing;
  final int total, completed, saved;
  final VoidCallback onEdit, onLibrary, onWishlist;
  final ValueChanged<Game> onOpen;

  const ProfileScreen({
    super.key,
    required this.profile,
    required this.playing,
    required this.total,
    required this.completed,
    required this.saved,
    required this.onEdit,
    required this.onLibrary,
    required this.onWishlist,
    required this.onOpen,
  });

  Widget stat(String label, int count, VoidCallback action) {
    return Expanded(
      child: InkWell(
        onTap: action,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
      children: [
        Center(child: ProfileAvatar(profile.username, profile.avatar)),
        const SizedBox(height: 10),
        Text(
          profile.username,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          profile.name,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        Center(
          child: SizedBox(
            width: 200,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.surfaceContainer,
                foregroundColor: colors.onSurface,
              ),
              onPressed: onEdit,
              child: const Text('Edit profile'),
            ),
          ),
        ),
        const SizedBox(height: 36),
        Material(
          color: colors.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: [
              stat('Games', total, onLibrary),
              stat('Completed', completed, onLibrary),
              stat('Wishlist', saved, onWishlist),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Currently playing',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            TextButton(onPressed: onLibrary, child: const Text('My library')),
          ],
        ),
        if (playing.isEmpty) const Text('No games currently playing.'),
        for (final game in playing)
          GameRow(
            game: game,
            subtitle:
                '${game.genre}   /   ${game.platforms.contains(profile.platform) ? profile.platform : game.platforms.first}',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onOpen(game),
          ),
      ],
    );
  }
}
