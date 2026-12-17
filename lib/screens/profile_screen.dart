import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/profile_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/piano_keys_strip.dart';
import '../widgets/profile_form_sheet.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _edit(BuildContext context) async {
    final provider = context.read<ProfileProvider>();
    final result = await ProfileFormSheet.show(context, provider.profile);
    if (result != null) await provider.save(result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final profile = context.watch<ProfileProvider>().profile;
    final isDark = context.watch<ThemeProvider>().isDark;

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Row(
                children: <Widget>[
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: scheme.primary,
                    child: Text(
                      profile.initials,
                      style: TextStyle(
                        color: scheme.onPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          profile.name.isEmpty ? 'Гость' : profile.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          profile.phone.isEmpty ? 'Телефон не указан' : profile.phone,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => _edit(context),
                icon: const Icon(Icons.edit_outlined),
                label: Text(profile.isComplete ? 'Изменить данные' : 'Заполнить данные'),
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Icon(Icons.lock_outline, size: 16, color: scheme.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Имя и телефон зашифрованы: Keychain (iOS) / Keystore (Android).',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const PianoKeysStrip(height: 18),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Тёмная тема'),
                subtitle: const Text('Сохраняется после перезапуска'),
                value: isDark,
                onChanged: (bool v) => context.read<ThemeProvider>().setDark(v),
              ),
              const Divider(),
              const _InfoTile(
                icon: Icons.place_outlined,
                title: 'Очные занятия',
                subtitle: 'Алматы · классы с акустическими фортепиано и роялем',
              ),
              const _InfoTile(
                icon: Icons.schedule,
                title: 'Часы работы',
                subtitle: 'Пн–Сб, 10:00–21:00',
              ),
              const _InfoTile(
                icon: Icons.music_note_outlined,
                title: 'Без онлайн-уроков',
                subtitle: 'Мы учим только вживую — за настоящим инструментом.',
              ),
              const Divider(),
              if (profile.isComplete)
                TextButton.icon(
                  onPressed: () => context.read<ProfileProvider>().clear(),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Удалить мои данные'),
                ),
              const SizedBox(height: 8),
              Center(
                child: Text('Nocturne v1.0.0', style: theme.textTheme.bodySmall),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.icon, required this.title, required this.subtitle});

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }
}
