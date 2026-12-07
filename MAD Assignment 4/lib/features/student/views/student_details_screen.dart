import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../models/student_model.dart';
import '../providers/student_providers.dart';
import '../widgets/sync_status_badge.dart';
import 'edit_student_screen.dart';

class StudentDetailsScreen extends ConsumerWidget {
  final String studentId;

  const StudentDetailsScreen({super.key, required this.studentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentAsync = ref.watch(studentDetailProvider(studentId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Profile'),
        actions: [
          studentAsync.when(
            data: (student) {
              if (student == null) return const SizedBox();
              return Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_rounded),
                    tooltip: 'Edit Profile',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditStudentScreen(student: student),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                    tooltip: 'Delete Profile',
                    onPressed: () => _confirmDelete(context, ref, student),
                  ),
                ],
              );
            },
            loading: () => const SizedBox(),
            error: (_, _) => const SizedBox(),
          ),
        ],
      ),
      body: studentAsync.when(
        data: (student) {
          if (student == null) {
            return const Center(
              child: Text('Student record not found or deleted.'),
            );
          }

          final nameParts = student.fullName.trim().split(' ');
          final initials = nameParts.length >= 2
              ? '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase()
              : student.fullName.isNotEmpty
                  ? student.fullName[0].toUpperCase()
                  : 'S';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Avatar & Name Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x08000000),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                        child: Text(
                          initials,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        student.fullName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${student.department}  •  ${student.semester}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.primaryLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SyncStatusBadge(status: student.syncStatus),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Academic & Identification Section
                _buildSectionCard(
                  title: 'Academic Details',
                  icon: Icons.school_outlined,
                  children: [
                    _buildDetailRow('Roll Number', student.rollNumber),
                    _buildDetailRow('Registration Number', student.registrationNumber),
                    _buildDetailRow('Department', student.department),
                    _buildDetailRow('Semester', student.semester),
                    _buildDetailRow('Session / Batch', student.session),
                    _buildDetailRow('Admission Date', student.admissionDate),
                  ],
                ),
                const SizedBox(height: 16),

                // Personal & Contact Section
                _buildSectionCard(
                  title: 'Personal & Contact Info',
                  icon: Icons.person_outline_rounded,
                  children: [
                    _buildDetailRow('Email Address', student.email),
                    _buildDetailRow('Phone Number', student.phone),
                    _buildDetailRow('Gender', student.gender),
                    _buildDetailRow('Date of Birth', student.dateOfBirth),
                    _buildDetailRow('Address', student.address),
                  ],
                ),
                const SizedBox(height: 16),

                // Synchronization Metadata
                _buildSectionCard(
                  title: 'Database Metadata',
                  icon: Icons.data_usage_rounded,
                  children: [
                    _buildDetailRow('Student ID', student.id),
                    _buildDetailRow('Sync Action', student.syncAction.toUpperCase()),
                    _buildDetailRow('Created At', student.createdAt),
                    _buildDetailRow('Last Updated', student.updatedAt),
                    if (student.lastSyncError != null)
                      _buildDetailRow('Last Sync Error', student.lastSyncError!, isError: true),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const Divider(height: 24, color: AppColors.border),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isError = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: isError ? AppColors.failed : AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, StudentModel student) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.failed),
              SizedBox(width: 8),
              Text('Delete Record?'),
            ],
          ),
          content: Text(
            'Are you sure you want to delete ${student.fullName}? This operation will mark the student deleted locally and synchronize deletion with Supabase cloud.',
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
                final repository = ref.read(studentRepositoryProvider);
                await repository.deleteStudent(student.id);

                ref.invalidate(studentListProvider);
                ref.invalidate(dashboardStatsProvider);

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Student record deleted locally & queued for sync.'),
                      backgroundColor: AppColors.failed,
                    ),
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
