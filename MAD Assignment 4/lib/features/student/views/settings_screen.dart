import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../providers/student_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivity = ref.watch(connectivityServiceProvider);
    final supabaseService = ref.watch(supabaseServiceProvider);
    final repository = ref.watch(studentRepositoryProvider);
    final syncService = ref.watch(syncServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings & Info'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App Identity Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryDark,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.school_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppConstants.shortAppName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Version ${AppConstants.appVersion} (Build 1)',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Assignment 4 Submission',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.accentGold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Cloud Database Status
            const Text(
              'Database Configuration',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),

            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.storage_rounded, color: AppColors.primary),
                    title: const Text('Local Database Solution'),
                    subtitle: const Text('SQLite (sqflite) • Local First Engine'),
                    trailing: const Icon(Icons.check_circle_rounded, color: AppColors.synced),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.cloud_outlined, color: AppColors.primaryLight),
                    title: const Text('Supabase Project URL'),
                    subtitle: const Text(AppConstants.supabaseUrl),
                    trailing: FutureBuilder<bool>(
                      future: supabaseService.testConnection(),
                      builder: (context, snapshot) {
                        final connected = snapshot.data ?? false;
                        return Icon(
                          connected ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                          color: connected ? AppColors.synced : AppColors.pending,
                        );
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.wifi_rounded, color: AppColors.primary),
                    title: const Text('Network Connectivity'),
                    subtitle: Text(connectivity.isOnline ? 'Online • Connected' : 'Offline Mode'),
                    trailing: Icon(
                      connectivity.isOnline ? Icons.signal_wifi_4_bar : Icons.signal_wifi_off,
                      color: connectivity.isOnline ? AppColors.synced : AppColors.pending,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Data Operations
            const Text(
              'Sync & Data Management',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),

            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.sync_rounded, color: AppColors.primary),
                    title: const Text('Trigger Manual Sync'),
                    subtitle: const Text('Upload local queue and download cloud updates'),
                    onTap: () async {
                      await syncService.syncPendingData();
                      ref.invalidate(dashboardStatsProvider);
                      ref.invalidate(studentListProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Manual synchronization triggered!')),
                        );
                      }
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.delete_sweep_rounded, color: AppColors.failed),
                    title: const Text('Reset Local SQLite Data'),
                    subtitle: const Text('Clears local SQLite database cache'),
                    onTap: () => _confirmResetDB(context, ref, repository),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // About & System Info
            const Text(
              'About Application',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Student Record Management System',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'This system implements an offline-first mobile database architecture with automated Supabase synchronization. Records are instantly stored in a local SQLite database, allowing uninterrupted CRUD functionality offline. When connectivity is available, the sync queue automatically reconciles changes with Supabase Cloud.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _confirmResetDB(
      BuildContext context, WidgetRef ref, dynamic repository) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reset Local Database?'),
          content: const Text(
            'This action will clear all local records in SQLite. Records already synced to Supabase can be redownloaded upon next sync.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.failed),
              onPressed: () async {
                Navigator.pop(dialogContext);
                await repository.resetLocalData();
                ref.invalidate(studentListProvider);
                ref.invalidate(dashboardStatsProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Local SQLite database reset completed.')),
                  );
                }
              },
              child: const Text('Reset Database'),
            ),
          ],
        );
      },
    );
  }
}
