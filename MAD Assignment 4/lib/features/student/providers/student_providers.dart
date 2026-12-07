import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:student_record/core/services/connectivity_service.dart';
import 'package:student_record/core/services/supabase_service.dart';
import 'package:student_record/core/services/sync_service.dart';
import '../models/student_model.dart';
import '../repositories/student_repository.dart';

// Service Providers
final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService();
  ref.onDispose(() => service.dispose());
  return service;
});

final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService();
});

final syncServiceProvider = ChangeNotifierProvider<SyncService>((ref) {
  final supabase = ref.watch(supabaseServiceProvider);
  final connectivity = ref.watch(connectivityServiceProvider);
  return SyncService(
    supabaseService: supabase,
    connectivityService: connectivity,
  );
});

final studentRepositoryProvider = Provider<StudentRepository>((ref) {
  final syncService = ref.watch(syncServiceProvider);
  return StudentRepository(syncService);
});

// Filter & Search State
class StudentFilterState {
  final String searchQuery;
  final String department;
  final String semester;
  final String sortBy;
  final bool ascending;

  StudentFilterState({
    this.searchQuery = '',
    this.department = 'All',
    this.semester = 'All',
    this.sortBy = 'full_name',
    this.ascending = true,
  });

  StudentFilterState copyWith({
    String? searchQuery,
    String? department,
    String? semester,
    String? sortBy,
    bool? ascending,
  }) {
    return StudentFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      department: department ?? this.department,
      semester: semester ?? this.semester,
      sortBy: sortBy ?? this.sortBy,
      ascending: ascending ?? this.ascending,
    );
  }
}

final studentFilterProvider = StateProvider<StudentFilterState>((ref) {
  return StudentFilterState();
});

// Student List State Notifier
class StudentListNotifier extends StateNotifier<AsyncValue<List<StudentModel>>> {
  final StudentRepository _repository;
  final StudentFilterState _filter;

  StudentListNotifier(this._repository, this._filter) : super(const AsyncValue.loading()) {
    loadStudents();
  }

  Future<void> loadStudents() async {
    try {
      state = const AsyncValue.loading();
      final students = await _repository.getStudents(
        searchQuery: _filter.searchQuery,
        department: _filter.department,
        semester: _filter.semester,
        sortBy: _filter.sortBy,
        ascending: _filter.ascending,
      );
      state = AsyncValue.data(students);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

final studentListProvider =
    StateNotifierProvider<StudentListNotifier, AsyncValue<List<StudentModel>>>((ref) {
  final repository = ref.watch(studentRepositoryProvider);
  final filter = ref.watch(studentFilterProvider);
  return StudentListNotifier(repository, filter);
});

// Dashboard Statistics & Analytics Providers
final dashboardStatsProvider = FutureProvider<Map<String, int>>((ref) async {
  final repository = ref.watch(studentRepositoryProvider);
  ref.watch(syncServiceProvider); // Refresh stats on sync state change
  ref.watch(studentListProvider); // Refresh stats on student list modification
  return await repository.getSyncCounts();
});

final departmentCountsProvider = FutureProvider<Map<String, int>>((ref) async {
  final repository = ref.watch(studentRepositoryProvider);
  ref.watch(studentListProvider);
  return await repository.getDepartmentCounts();
});

final semesterCountsProvider = FutureProvider<Map<String, int>>((ref) async {
  final repository = ref.watch(studentRepositoryProvider);
  ref.watch(studentListProvider);
  return await repository.getSemesterCounts();
});

// Single Student Detail Provider
final studentDetailProvider =
    FutureProvider.family<StudentModel?, String>((ref, id) async {
  final repository = ref.watch(studentRepositoryProvider);
  ref.watch(studentListProvider);
  return await repository.getStudentById(id);
});
