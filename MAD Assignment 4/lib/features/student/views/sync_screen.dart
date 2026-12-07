import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/database_helper.dart';
import '../models/sync_queue_item.dart';
import '../providers/student_providers.dart';
import '../widgets/stat_card.dart';

class SyncScreen extends ConsumerWidget {
  const SyncScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivity = ref.watch(connectivityServiceProvider);
    final syncService = ref.watch(syncServiceProvider);
    final isOnline = connectivity.isOnline;
    final statsAsync = ref.watch(dashboardStatsProvider);

    final timeFormatter = DateFormat('yyyy-MM-dd HH:mm:ss');
    final lastSyncString = syncService.lastSyncTime != null
        ? timeFormatter.format(syncService.lastSyncTime!)
        : 'Never';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cloud Synchronization Engine'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Queue',
            onPressed: () {
              syncService.refreshSyncCounts();
              ref.invalidate(dashboardStatsProvider);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await syncService.syncPendingData();
          ref.invalidate(dashboardStatsProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Network & Trigger Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isOnline
                                ? AppColors.synced.withValues(alpha: 0.12)
                                : AppColors.pending.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                            color: isOnline ? AppColors.synced : AppColors.pending,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isOnline ? 'Network Online' : 'Network Offline',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Last Sync: $lastSyncString',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: syncService.isSyncing
                            ? AppColors.syncing
                            : AppColors.primary,
                      ),
                      onPressed: syncService.isSyncing
                          ? null
                          : () async {
                              final result = await syncService.syncPendingData();
                              ref.invalidate(dashboardStatsProvider);
                              ref.invalidate(studentListProvider);

                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      result.errorMessage != null
                                          ? 'Sync finished with warnings: ${result.errorMessage}'
                                          : 'Sync complete! ${result.syncedCount} items synchronized.',
                                    ),
                                    backgroundColor: result.errorMessage != null
                                        ? AppColors.pending
                                        : AppColors.synced,
                                  ),
                                );
                              }
                            },
                      icon: syncService.isSyncing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.sync_rounded),
                      label: Text(
                        syncService.isSyncing
                            ? 'Syncing with Supabase...'
                            : 'Sync Now with Cloud',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Queue Breakdown',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              statsAsync.when(
                data: (stats) {
                  final pending = stats['pending'] ?? 0;
                  final syncing = stats['syncing'] ?? 0;
                  final synced = stats['synced'] ?? 0;

                  return GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.5,
                    children: [
                      StatCard(
                        title: 'Pending Queue',
                        value: '$pending',
                        icon: Icons.hourglass_empty_rounded,
                        iconBgColor: AppColors.pending.withValues(alpha: 0.15),
                        iconColor: AppColors.pending,
                        subtitle: 'Waiting for upload',
                      ),
                      StatCard(
                        title: 'In Sync Progress',
                        value: '$syncing',
                        icon: Icons.sync_rounded,
                        iconBgColor: AppColors.syncing.withValues(alpha: 0.12),
                        iconColor: AppColors.syncing,
                        subtitle: 'Currently processing',
                      ),
                      StatCard(
                        title: 'Synced Cloud',
                        value: '$synced',
                        icon: Icons.cloud_done_rounded,
                        iconBgColor: AppColors.synced.withValues(alpha: 0.12),
                        iconColor: AppColors.synced,
                        subtitle: 'Verified in Supabase',
                      ),
                      StatCard(
                        title: 'Sync Failures',
                        value: '${syncService.failedCount}',
                        icon: Icons.warning_amber_rounded,
                        iconBgColor: AppColors.failed.withValues(alpha: 0.12),
                        iconColor: AppColors.failed,
                        subtitle: 'Retry queued',
                      ),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Text('Error: $err'),
              ),

              const SizedBox(height: 24),

              const Text(
                'Pending Queue Items',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              FutureBuilder<List<SyncQueueItem>>(
                future: DatabaseHelper.instance.getSyncQueue(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final queue = snapshot.data ?? [];

                  if (queue.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.check_circle_outline_rounded,
                              size: 48, color: AppColors.synced),
                          SizedBox(height: 12),
                          Text(
                            'All Records Synchronized!',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'No pending sync operations in local queue.',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: queue.length,
                    itemBuilder: (context, index) {
                      final item = queue[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                item.action[0].toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Action: ${item.action.toUpperCase()} • ID: ${item.studentId.substring(0, 8)}...',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Attempts: ${item.attemptCount} • Enqueued: ${item.createdAt.substring(0, 10)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  if (item.lastError != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Error: ${item.lastError}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.failed,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.sync_problem_rounded, color: AppColors.primary),
                              tooltip: 'Retry Item',
                              onPressed: () async {
                                await syncService.syncPendingData();
                                ref.invalidate(dashboardStatsProvider);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
