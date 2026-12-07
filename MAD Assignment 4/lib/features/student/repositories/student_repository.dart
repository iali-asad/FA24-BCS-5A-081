import 'package:student_record/core/database/database_helper.dart';
import 'package:student_record/core/services/sync_service.dart';
import '../models/student_model.dart';
import '../models/sync_queue_item.dart';

class StudentRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final SyncService _syncService;

  StudentRepository(this._syncService);

  Future<List<StudentModel>> getStudents({
    String? searchQuery,
    String? department,
    String? semester,
    String sortBy = 'full_name',
    bool ascending = true,
  }) async {
    return await _dbHelper.getAllStudents(
      searchQuery: searchQuery,
      department: department,
      semester: semester,
      sortBy: sortBy,
      ascending: ascending,
    );
  }

  Future<StudentModel?> getStudentById(String id) async {
    return await _dbHelper.getStudentById(id);
  }

  Future<void> addStudent(StudentModel student) async {
    // 1. Validate Roll Number Uniqueness
    final existingRoll = await _dbHelper.getStudentByRollNumber(student.rollNumber);
    if (existingRoll != null) {
      throw Exception('Roll Number "${student.rollNumber}" already exists.');
    }

    // 2. Validate Registration Number Uniqueness
    final existingReg = await _dbHelper.getStudentByRegNumber(student.registrationNumber);
    if (existingReg != null) {
      throw Exception('Registration Number "${student.registrationNumber}" already exists.');
    }

    // 3. Prepare student model with pending sync
    final pendingStudent = student.copyWith(
      syncStatus: SyncStatus.pending,
      syncAction: SyncAction.create,
      updatedAt: DateTime.now().toUtc().toIso8601String(),
    );

    // 4. Save locally first
    await _dbHelper.insertStudent(pendingStudent);

    // 5. Enqueue sync task
    await _dbHelper.enqueueSyncItem(
      SyncQueueItem(
        studentId: pendingStudent.id,
        action: SyncAction.create,
        createdAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );

    // 6. Trigger sync asynchronously
    _syncService.syncPendingData();
  }

  Future<void> updateStudent(StudentModel student) async {
    // 1. Check Roll Number Uniqueness
    final existingRoll = await _dbHelper.getStudentByRollNumber(student.rollNumber, excludeId: student.id);
    if (existingRoll != null) {
      throw Exception('Roll Number "${student.rollNumber}" is used by another student.');
    }

    // 2. Check Registration Number Uniqueness
    final existingReg = await _dbHelper.getStudentByRegNumber(student.registrationNumber, excludeId: student.id);
    if (existingReg != null) {
      throw Exception('Registration Number "${student.registrationNumber}" is used by another student.');
    }

    // 3. Update student model with pending status
    final updatedStudent = student.copyWith(
      syncStatus: SyncStatus.pending,
      syncAction: SyncAction.update,
      updatedAt: DateTime.now().toUtc().toIso8601String(),
    );

    // 4. Save locally
    await _dbHelper.updateStudent(updatedStudent);

    // 5. Enqueue sync item
    await _dbHelper.enqueueSyncItem(
      SyncQueueItem(
        studentId: updatedStudent.id,
        action: SyncAction.update,
        createdAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );

    // 6. Trigger background sync
    _syncService.syncPendingData();
  }

  Future<void> deleteStudent(String studentId) async {
    // 1. Mark student deleted locally
    await _dbHelper.markStudentDeletedLocally(studentId);

    // 2. Enqueue delete action
    await _dbHelper.enqueueSyncItem(
      SyncQueueItem(
        studentId: studentId,
        action: SyncAction.delete,
        createdAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );

    // 3. Trigger background sync
    _syncService.syncPendingData();
  }

  Future<Map<String, int>> getSyncCounts() async {
    return await _dbHelper.getSyncCounts();
  }

  Future<Map<String, int>> getDepartmentCounts() async {
    return await _dbHelper.getDepartmentCounts();
  }

  Future<Map<String, int>> getSemesterCounts() async {
    return await _dbHelper.getSemesterCounts();
  }

  Future<void> resetLocalData() async {
    await _dbHelper.clearAllData();
    await _syncService.refreshSyncCounts();
  }
}
