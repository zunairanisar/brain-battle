import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../main.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late StorageService _storage;
  bool _isDark = true;
  bool _isSound = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _storage = await StorageService.init();
    setState(() {
      _isDark = _storage.isDarkMode();
      _isSound = _storage.isSoundEnabled();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SwitchListTile(
              title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Toggle light and dark background theme'),
              value: _isDark,
              activeColor: const Color(0xFF6366F1),
              onChanged: (val) async {
                await _storage.setDarkMode(val);
                setState(() {
                  _isDark = val;
                });
                BrainBattleApp.themeNotifier.value = val ? ThemeMode.dark : ThemeMode.light;
              },
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('Sound Effects', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Enable in-game audio cues'),
              value: _isSound,
              activeColor: const Color(0xFF6366F1),
              onChanged: (val) async {
                await _storage.setSoundEnabled(val);
                setState(() {
                  _isSound = val;
                });
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.restore_rounded, color: Colors.red),
              title: const Text('Reset High Scores', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Reset High Scores?'),
                    content: const Text('This will permanently delete all your best scores.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Reset', style: TextStyle(color: Colors.red))),
                    ],
                  ),
                );

                if (confirm == true) {
                  await _storage.resetAllHighScores();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('High scores reset successfully.')),
                    );
                  }
                }
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: const Text('About Brain Battle'),
              subtitle: const Text('Version 1.0.0 • Mobile Brain Trainer'),
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'Brain Battle',
                  applicationVersion: '1.0.0',
                  applicationLegalese: '© 2026 Brain Battle Team. All rights reserved.',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}