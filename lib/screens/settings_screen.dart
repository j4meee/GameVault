import 'package:material_ui/material_ui.dart';

import '../services/game_store.dart';

class SettingsScreen extends StatefulWidget {
  final GameStore store;
  final VoidCallback onThemeChanged;
  const SettingsScreen({
    super.key,
    required this.store,
    required this.onThemeChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool saving = false;

  Future<void> save(String key, bool value) async {
    setState(() => saving = true);
    try {
      final ok = await widget.store.preferences.setBool(key, value);
      if (!ok) throw StateError('Save failed');
      if (key != 'showCompleted') widget.onThemeChanged();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save this setting. Try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> clearHistory() async {
    final clear = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Clear recent searches?'),
        content: const Text('Your wishlist and library will stay the same.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (clear != true || !mounted) return;
    var message = 'Recent searches cleared.';
    try {
      if (!await widget.store.preferences.remove('recentSearches')) {
        throw StateError('Clear failed');
      }
    } catch (_) {
      message = 'Could not clear recent searches. Try again.';
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void showPrivacy() {
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Privacy'),
        content: const Text(
          'GameVault saves your profile, wishlist, library, recent searches and settings on this device or in this browser. Anyone using the same app or browser profile can see them. Clearing app or site data removes them.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget section(String title, Widget first, Widget second) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 14),
        Material(
          color: Theme.of(context).colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              first,
              const Divider(height: 1, indent: 16, endIndent: 16),
              second,
            ],
          ),
        ),
        const SizedBox(height: 26),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = widget.store.preferences;
    final system = prefs.getBool('systemTheme') ?? false;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 20),
      children: [
        section(
          'Appearance',
          SwitchListTile(
            title: const Text('Dark mode'),
            value: system
                ? Theme.of(context).brightness == Brightness.dark
                : prefs.getBool('darkMode') ?? true,
            onChanged: saving || system
                ? null
                : (value) => save('darkMode', value),
          ),
          SwitchListTile(
            title: const Text('Use system theme'),
            value: system,
            onChanged: saving ? null : (value) => save('systemTheme', value),
          ),
        ),
        section(
          'Collection',
          SwitchListTile(
            title: const Text('Show completed games'),
            value: prefs.getBool('showCompleted') ?? true,
            onChanged: saving ? null : (value) => save('showCompleted', value),
          ),
          ListTile(
            title: const Text('Clear recent searches'),
            trailing: const Icon(Icons.chevron_right),
            onTap: clearHistory,
          ),
        ),
        section(
          'About',
          const ListTile(title: Text('App version'), trailing: Text('1.0.0')),
          ListTile(
            title: const Text('Privacy'),
            trailing: const Icon(Icons.chevron_right),
            onTap: showPrivacy,
          ),
        ),
      ],
    );
  }
}
