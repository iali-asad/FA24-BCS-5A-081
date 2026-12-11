import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../../core/storage_manager.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool soundEnabled = StorageManager.isSoundEnabled();
  bool musicEnabled = StorageManager.isMusicEnabled();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('SETTINGS', style: TextStyle(color: AppColors.neonCyan, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Sound Effects', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              secondary: const Icon(Icons.volume_up, color: AppColors.neonCyan),
              value: soundEnabled,
              activeColor: AppColors.neonCyan,
              onChanged: (val) {
                setState(() => soundEnabled = val);
                StorageManager.setSoundEnabled(val);
              },
            ),
            SwitchListTile(
              title: const Text('Background Music', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              secondary: const Icon(Icons.music_note, color: AppColors.neonPink),
              value: musicEnabled,
              activeColor: AppColors.neonPink,
              onChanged: (val) {
                setState(() => musicEnabled = val);
                StorageManager.setMusicEnabled(val);
              },
            ),
          ],
        ),
      ),
    );
  }
}
