import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const _SettingsSection(title: 'Appearance'),
          ListTile(
            leading: const Icon(Icons.brightness_medium),
            title: const Text('Theme Mode'),
            subtitle: Text(themeProvider.themeModeLabel),
            onTap: () => _showThemeDialog(context, themeProvider),
          ),
          const Divider(),
          const _SettingsSection(title: 'About'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Version'),
            trailing: Text('1.0.0'),
          ),
        ],
      ),
    );
  }

  void _showThemeDialog(BuildContext context, ThemeProvider themeProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ThemeOption(
              label: 'System Default',
              mode: ThemeMode.system,
              selected: themeProvider.themeMode == ThemeMode.system,
              onSelect: (mode) {
                themeProvider.setThemeMode(mode);
                Navigator.pop(context);
              },
            ),
            _ThemeOption(
              label: 'Light',
              mode: ThemeMode.light,
              selected: themeProvider.themeMode == ThemeMode.light,
              onSelect: (mode) {
                themeProvider.setThemeMode(mode);
                Navigator.pop(context);
              },
            ),
            _ThemeOption(
              label: 'Dark',
              mode: ThemeMode.dark,
              selected: themeProvider.themeMode == ThemeMode.dark,
              onSelect: (mode) {
                themeProvider.setThemeMode(mode);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;

  const _SettingsSection({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final String label;
  final ThemeMode mode;
  final bool selected;
  final Function(ThemeMode) onSelect;

  const _ThemeOption({
    required this.label,
    required this.mode,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return RadioGroup<ThemeMode>(
      groupValue: selected ? mode : null,
      onChanged: (value) => onSelect(mode),
      child: RadioListTile<ThemeMode>(title: Text(label), value: mode),
    );
  }
}
