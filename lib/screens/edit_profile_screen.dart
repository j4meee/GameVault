import 'package:material_ui/material_ui.dart';

import '../models/profile.dart';
import '../services/game_store.dart';
import '../widgets/profile_avatar.dart';

class EditProfileScreen extends StatefulWidget {
  final Profile profile;
  final GameStore store;
  const EditProfileScreen({
    super.key,
    required this.profile,
    required this.store,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final form = GlobalKey<FormState>();
  late String name = widget.profile.name;
  late String username = widget.profile.username;
  late String platform = widget.profile.platform;
  late String avatar = widget.profile.avatar;
  bool saving = false;

  Future<void> changeAvatar() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final option in ['Initials', ...ProfileAvatar.icons.keys])
              ListTile(
                leading: ProfileAvatar(username, option, radius: 18),
                title: Text(option),
                trailing: option == avatar ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(sheet, option),
              ),
          ],
        ),
      ),
    );
    if (mounted && choice != null) setState(() => avatar = choice);
  }

  Future<void> save() async {
    if (saving || !form.currentState!.validate()) return;
    setState(() => saving = true);
    final profile = Profile(
      name: name.trim(),
      username: username.trim(),
      platform: platform,
      avatar: avatar,
    );
    try {
      if (!await widget.store.saveProfile(profile)) {
        throw StateError('Save failed');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save your profile. Try again.'),
        ),
      );
      return;
    }
    if (mounted) Navigator.pop(context, profile);
  }

  String? requiredText(String? value) =>
      value == null || value.trim().isEmpty ? 'Enter a value' : null;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final decoration = InputDecoration(
      filled: true,
      fillColor: colors.surfaceContainer,
      border: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(15),
      ),
    );
    final label = TextStyle(
      color: colors.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );
    return PopScope(
      canPop: !saving,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          titleSpacing: 0,
          title: const Text(
            'Edit profile',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: form,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 42, 20, 24),
                  children: [
                    Center(child: ProfileAvatar(username, avatar)),
                    TextButton(
                      onPressed: saving ? null : changeAvatar,
                      child: const Text('Change avatar'),
                    ),
                    const SizedBox(height: 34),
                    Text('Display name', style: label),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: name,
                      enabled: !saving,
                      decoration: decoration.copyWith(hintText: 'Display name'),
                      validator: requiredText,
                      textInputAction: TextInputAction.next,
                      onChanged: (value) => name = value,
                    ),
                    const SizedBox(height: 22),
                    Text('Username', style: label),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: username,
                      enabled: !saving,
                      decoration: decoration.copyWith(hintText: 'Username'),
                      validator: requiredText,
                      onChanged: (value) => setState(() => username = value),
                    ),
                    const SizedBox(height: 22),
                    Text('Favorite platform', style: label),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: platform,
                      decoration: decoration,
                      items: [
                        for (final option in Profile.platforms)
                          DropdownMenuItem(value: option, child: Text(option)),
                      ],
                      onChanged: saving ? null : (value) => platform = value!,
                    ),
                    const SizedBox(height: 48),
                    FilledButton(
                      onPressed: saving ? null : save,
                      child: const Text('Save changes'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
