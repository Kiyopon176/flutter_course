import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/app/routes.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../books/models/book_subject.dart';
import '../state/auth_model.dart';
import '../state/settings_model.dart';
import 'profile_header.dart';

/// Profile tab: photo, dark mode, the catalogue's default subject, About,
/// sign out. Every setting survives a restart (SharedPreferences).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final sure = await confirm(
      context,
      title: 'Sign out?',
      message: 'You will need to sign in again to see your shelf.',
      yes: 'Sign out',
    );
    if (!sure || !context.mounted) return;
    await context.read<AuthModel>().signOut();
    if (!context.mounted) return;
    await Navigator.pushNamedAndRemoveUntil(
      context,
      Routes.login,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          const ProfileHeader(),
          const Divider(height: 32),
          SwitchListTile(
            title: const Text('Dark mode'),
            secondary: const Icon(Icons.dark_mode_outlined),
            value: settings.darkMode,
            onChanged: (v) => context.read<SettingsModel>().setDarkMode(v),
          ),
          ListTile(
            leading: const Icon(Icons.filter_list),
            title: const Text('Default subject'),
            subtitle: const Text('Used when the app starts'),
            trailing: DropdownButton<BookSubject>(
              value: settings.defaultSubject,
              items: [
                for (final s in BookSubject.values)
                  DropdownMenuItem(value: s, child: Text(s.label)),
              ],
              onChanged: (s) {
                if (s != null) {
                  context.read<SettingsModel>().setDefaultSubject(s);
                }
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.pushNamed(context, Routes.about),
          ),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}
