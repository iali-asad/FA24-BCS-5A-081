import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../providers/student_providers.dart';
import '../widgets/student_card.dart';
import 'student_details_screen.dart';

class DepartmentsScreen extends ConsumerStatefulWidget {
  const DepartmentsScreen({super.key});

  @override
  ConsumerState<DepartmentsScreen> createState() => _DepartmentsScreenState();
}

class _DepartmentsScreenState extends ConsumerState<DepartmentsScreen> {
  String? _selectedDept;

  @override
  Widget build(BuildContext context) {
    final deptStatsAsync = ref.watch(departmentCountsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedDept == null ? 'Academic Departments' : _selectedDept!),
        leading: _selectedDept != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () {
                  setState(() {
                    _selectedDept = null;
                  });
                },
              )
            : null,
      ),
      body: _selectedDept == null
          ? _buildDepartmentGrid(context, deptStatsAsync)
          : _buildDepartmentStudents(context, _selectedDept!),
    );
  }

  Widget _buildDepartmentGrid(
      BuildContext context, AsyncValue<Map<String, int>> deptStatsAsync) {
    return deptStatsAsync.when(
      data: (deptCounts) {
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: AppConstants.departments.length,
          itemBuilder: (context, index) {
            final deptName = AppConstants.departments[index];
            final count = deptCounts[deptName] ?? 0;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.school_rounded,
                    color: AppColors.primary,
                  ),
                ),
                title: Text(
                  deptName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                subtitle: Text(
                  '$count Registered Student${count == 1 ? '' : 's'}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
                trailing: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  ),
                ),
                onTap: () {
                  setState(() {
                    _selectedDept = deptName;
                  });
                },
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error: $err')),
    );
  }

  Widget _buildDepartmentStudents(BuildContext context, String department) {
    // Override filter temporarily for this view
    final repository = ref.watch(studentRepositoryProvider);

    return FutureBuilder(
      future: repository.getStudents(department: department),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final students = snapshot.data ?? [];

        if (students.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.folder_off_rounded,
                  size: 64,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: 16),
                Text(
                  'No Students in $department',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: students.length,
          itemBuilder: (context, index) {
            final student = students[index];
            return StudentCard(
              student: student,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => StudentDetailsScreen(studentId: student.id),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
