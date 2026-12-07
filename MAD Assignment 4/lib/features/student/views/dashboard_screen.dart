import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../providers/student_providers.dart';
import '../widgets/stat_card.dart';
import '../widgets/student_card.dart';
import 'add_student_screen.dart';
import 'student_details_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivity = ref.watch(connectivityServiceProvider);
    final syncService = ref.watch(syncServiceProvider);
    final isOnline = connectivity.isOnline;
    final statsAsync = ref.watch(dashboardStatsProvider);
    final deptStatsAsync = ref.watch(departmentCountsProvider);
    final semesterStatsAsync = ref.watch(semesterCountsProvider);
    final studentListAsync = ref.watch(studentListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.school_rounded, color: AppColors.accentGold),
            SizedBox(width: 10),
            Text(AppConstants.shortAppName),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync_rounded),
            tooltip: 'Sync Now',
            onPressed: () {
              syncService.syncPendingData();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardStatsProvider);
          ref.invalidate(departmentCountsProvider);
          ref.invalidate(semesterCountsProvider);
          ref.invalidate(studentListProvider);
          await syncService.syncPendingData();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Online / Offline Network Banner
              _buildNetworkBanner(isOnline, syncService.isSyncing),
              const SizedBox(height: 16),

              // Header Greeting Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F0F172A),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Welcome Back!',
                            style: TextStyle(
                              color: AppColors.accentGold,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Student Management',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isOnline
                                ? 'Cloud Sync Active • SQLite Local Storage'
                                : 'Offline Mode • Local DB Active',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentGold,
                        foregroundColor: AppColors.primaryDark,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddStudentScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: const Text('Add Student'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Statistics Section
              const Text(
                'Overview Statistics',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              statsAsync.when(
                data: (stats) {
                  final total = stats['total'] ?? 0;
                  final pending = stats['pending'] ?? 0;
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
                        title: 'Total Students',
                        value: '$total',
                        icon: Icons.people_alt_rounded,
                        iconBgColor: AppColors.primaryLight.withValues(alpha: 0.12),
                        iconColor: AppColors.primaryLight,
                        subtitle: 'Enrolled in Local DB',
                      ),
                      deptStatsAsync.when(
                        data: (depts) => StatCard(
                          title: 'Departments',
                          value: '${depts.length}',
                          icon: Icons.account_balance_rounded,
                          iconBgColor: AppColors.primaryDark.withValues(alpha: 0.12),
                          iconColor: AppColors.primaryDark,
                          subtitle: 'Active Faculties',
                        ),
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (_, _) => const StatCard(
                          title: 'Departments',
                          value: '0',
                          icon: Icons.account_balance_rounded,
                          iconBgColor: AppColors.border,
                          iconColor: AppColors.textSecondary,
                        ),
                      ),
                      StatCard(
                        title: 'Synced Records',
                        value: '$synced',
                        icon: Icons.cloud_done_rounded,
                        iconBgColor: AppColors.synced.withValues(alpha: 0.12),
                        iconColor: AppColors.synced,
                        subtitle: 'In Supabase Cloud',
                      ),
                      StatCard(
                        title: 'Pending Sync',
                        value: '$pending',
                        icon: Icons.cloud_upload_rounded,
                        iconBgColor: AppColors.pending.withValues(alpha: 0.15),
                        iconColor: AppColors.pending,
                        subtitle: 'Queued for Cloud',
                      ),
                    ],
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, _) => Text('Error loading stats: $err'),
              ),

              const SizedBox(height: 24),

              // Department Distribution Section
              const Text(
                'Department Distribution',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              deptStatsAsync.when(
                data: (depts) {
                  if (depts.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Text(
                        'No department records found. Add students to see breakdown.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    );
                  }
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: depts.entries.map((entry) {
                        return Container(
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryLight,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                entry.key,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${entry.value}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
                loading: () => const CircularProgressIndicator(),
                error: (_, _) => const SizedBox(),
              ),

              const SizedBox(height: 24),

              // Semester Breakdown
              const Text(
                'Semester Distribution',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              semesterStatsAsync.when(
                data: (semesters) {
                  if (semesters.isEmpty) {
                    return const SizedBox();
                  }
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.semesters.map((sem) {
                      final count = semesters[sem] ?? 0;
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: count > 0 ? AppColors.surface : AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: count > 0 ? AppColors.primaryLight : AppColors.border,
                          ),
                        ),
                        child: Text(
                          '$sem: $count',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: count > 0 ? FontWeight.bold : FontWeight.normal,
                            color: count > 0 ? AppColors.primary : AppColors.textMuted,
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
                loading: () => const SizedBox(),
                error: (_, _) => const SizedBox(),
              ),

              const SizedBox(height: 24),

              // Recently Added Students
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recently Added Students',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      ref.read(studentFilterProvider.notifier).state =
                          StudentFilterState();
                    },
                    child: const Text('View All'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              studentListAsync.when(
                data: (students) {
                  if (students.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.group_add_outlined,
                            size: 48,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No Students Registered Yet',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Tap the button below to add your first student record.',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AddStudentScreen(),
                                ),
                              );
                            },
                            child: const Text('Add Student Record'),
                          ),
                        ],
                      ),
                    );
                  }

                  // Display up to 5 recent students
                  final recentList = students.take(5).toList();

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: recentList.length,
                    itemBuilder: (context, index) {
                      final student = recentList[index];
                      return StudentCard(
                        student: student,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  StudentDetailsScreen(studentId: student.id),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, _) => Text('Error loading students: $err'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNetworkBanner(bool isOnline, bool isSyncing) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isOnline
            ? (isSyncing ? AppColors.syncing.withValues(alpha: 0.1) : AppColors.synced.withValues(alpha: 0.1))
            : AppColors.pending.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isOnline
              ? (isSyncing ? AppColors.syncing : AppColors.synced)
              : AppColors.pending,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isOnline
                ? (isSyncing ? Icons.sync_rounded : Icons.wifi_rounded)
                : Icons.wifi_off_rounded,
            color: isOnline
                ? (isSyncing ? AppColors.syncing : AppColors.synced)
                : AppColors.pending,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isOnline
                  ? (isSyncing
                      ? 'Synchronizing records with Supabase cloud...'
                      : 'Connected to Internet • Supabase Cloud Active')
                  : 'Offline Mode Active • Saved locally to SQLite DB',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isOnline
                    ? (isSyncing ? AppColors.syncing : AppColors.synced)
                    : AppColors.pending,
              ),
            ),
          ),
          if (isSyncing)
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
    );
  }
}
