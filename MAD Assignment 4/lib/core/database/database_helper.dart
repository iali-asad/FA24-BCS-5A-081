import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../features/student/models/student_model.dart';
import '../../features/student/models/sync_queue_item.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('student_record.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    const studentTable = '''
      CREATE TABLE students (
        id TEXT PRIMARY KEY,
        full_name TEXT NOT NULL,
        roll_number TEXT NOT NULL UNIQUE,
        registration_number TEXT NOT NULL UNIQUE,
        email TEXT NOT NULL,
        phone TEXT NOT NULL,
        gender TEXT NOT NULL,
        department TEXT NOT NULL,
        semester TEXT NOT NULL,
        session TEXT NOT NULL,
        address TEXT NOT NULL,
        date_of_birth TEXT NOT NULL,
        admission_date TEXT NOT NULL,
        profile_image TEXT,
        sync_status TEXT NOT NULL,
        sync_action TEXT NOT NULL,
        last_sync_error TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''';

    const syncQueueTable = '''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id TEXT NOT NULL,
        action TEXT NOT NULL,
        attempt_count INTEGER NOT NULL DEFAULT 0,
        last_error TEXT,
        created_at TEXT NOT NULL
      )
    ''';

    await db.execute(studentTable);
    await db.execute(syncQueueTable);

    await db.execute('CREATE INDEX idx_sq_students_roll ON students(roll_number)');
    await db.execute('CREATE INDEX idx_sq_students_reg ON students(registration_number)');
    await db.execute('CREATE INDEX idx_sq_students_dept ON students(department)');
    await db.execute('CREATE INDEX idx_sq_students_sync ON students(sync_status)');
  }

  // Student CRUD Operations
  Future<int> insertStudent(StudentModel student) async {
    final db = await instance.database;
    return await db.insert(
      'students',
      student.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateStudent(StudentModel student) async {
    final db = await instance.database;
    return await db.update(
      'students',
      student.toMap(),
      where: 'id = ?',
      whereArgs: [student.id],
    );
  }

  Future<StudentModel?> getStudentById(String id) async {
    final db = await instance.database;
    final maps = await db.query(
      'students',
      where: 'id = ? AND is_deleted = 0',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return StudentModel.fromMap(maps.first);
    }
    return null;
  }

  Future<List<StudentModel>> getAllStudents({
    String? searchQuery,
    String? department,
    String? semester,
    String sortBy = 'full_name', // 'full_name' or 'registration_number'
    bool ascending = true,
  }) async {
    final db = await instance.database;
    List<String> whereClauses = ['is_deleted = 0'];
    List<dynamic> whereArgs = [];

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      whereClauses.add(
          '(full_name LIKE ? OR roll_number LIKE ? OR registration_number LIKE ? OR email LIKE ?)');
      whereArgs.addAll([q, q, q, q]);
    }

    if (department != null && department.isNotEmpty && department != 'All') {
      whereClauses.add('department = ?');
      whereArgs.add(department);
    }

    if (semester != null && semester.isNotEmpty && semester != 'All') {
      whereClauses.add('semester = ?');
      whereArgs.add(semester);
    }

    final whereString = whereClauses.join(' AND ');
    final order = ascending ? 'ASC' : 'DESC';

    String orderByColumn = 'full_name';
    if (sortBy == 'registration_number') {
      orderByColumn = 'registration_number';
    } else if (sortBy == 'roll_number') {
      orderByColumn = 'roll_number';
    } else if (sortBy == 'created_at') {
      orderByColumn = 'created_at';
    }

    final maps = await db.query(
      'students',
      where: whereString,
      whereArgs: whereArgs,
      orderBy: '$orderByColumn $order',
    );

    return maps.map((map) => StudentModel.fromMap(map)).toList();
  }

  Future<List<StudentModel>> getPendingSyncStudents() async {
    final db = await instance.database;
    final maps = await db.query(
      'students',
      where: 'sync_status = ? OR sync_status = ?',
      whereArgs: [SyncStatus.pending, SyncStatus.failed],
    );
    return maps.map((map) => StudentModel.fromMap(map)).toList();
  }

  Future<StudentModel?> getStudentByRollNumber(String rollNumber, {String? excludeId}) async {
    final db = await instance.database;
    String where = 'roll_number = ? AND is_deleted = 0';
    List<dynamic> args = [rollNumber.trim()];
    if (excludeId != null) {
      where += ' AND id != ?';
      args.add(excludeId);
    }
    final maps = await db.query('students', where: where, whereArgs: args);
    if (maps.isNotEmpty) {
      return StudentModel.fromMap(maps.first);
    }
    return null;
  }

  Future<StudentModel?> getStudentByRegNumber(String regNumber, {String? excludeId}) async {
    final db = await instance.database;
    String where = 'registration_number = ? AND is_deleted = 0';
    List<dynamic> args = [regNumber.trim()];
    if (excludeId != null) {
      where += ' AND id != ?';
      args.add(excludeId);
    }
    final maps = await db.query('students', where: where, whereArgs: args);
    if (maps.isNotEmpty) {
      return StudentModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> markStudentDeletedLocally(String studentId) async {
    final db = await instance.database;
    final now = DateTime.now().toUtc().toIso8601String();
    return await db.update(
      'students',
      {
        'is_deleted': 1,
        'sync_status': SyncStatus.pending,
        'sync_action': SyncAction.delete,
        'updated_at': now,
      },
      where: 'id = ?',
      whereArgs: [studentId],
    );
  }

  Future<int> hardDeleteStudent(String studentId) async {
    final db = await instance.database;
    return await db.delete(
      'students',
      where: 'id = ?',
      whereArgs: [studentId],
    );
  }

  // Sync Queue Operations
  Future<int> enqueueSyncItem(SyncQueueItem item) async {
    final db = await instance.database;
    // Remove duplicate queue entries for the same student
    await db.delete('sync_queue', where: 'student_id = ?', whereArgs: [item.studentId]);
    return await db.insert('sync_queue', item.toMap());
  }

  Future<List<SyncQueueItem>> getSyncQueue() async {
    final db = await instance.database;
    final maps = await db.query('sync_queue', orderBy: 'id ASC');
    return maps.map((map) => SyncQueueItem.fromMap(map)).toList();
  }

  Future<int> deleteSyncQueueItem(int queueId) async {
    final db = await instance.database;
    return await db.delete('sync_queue', where: 'id = ?', whereArgs: [queueId]);
  }

  Future<int> updateSyncQueueAttempt(int queueId, int attempts, String? error) async {
    final db = await instance.database;
    return await db.update(
      'sync_queue',
      {
        'attempt_count': attempts,
        'last_error': error,
      },
      where: 'id = ?',
      whereArgs: [queueId],
    );
  }

  // Dashboard Aggregation & Statistics
  Future<Map<String, int>> getSyncCounts() async {
    final db = await instance.database;
    final pending = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM students WHERE sync_status = '${SyncStatus.pending}' OR sync_status = '${SyncStatus.failed}'")) ??
        0;
    final syncing = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM students WHERE sync_status = '${SyncStatus.syncing}'")) ??
        0;
    final synced = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM students WHERE sync_status = '${SyncStatus.synced}' AND is_deleted = 0")) ??
        0;
    final totalActive = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM students WHERE is_deleted = 0")) ??
        0;

    return {
      'pending': pending,
      'syncing': syncing,
      'synced': synced,
      'total': totalActive,
    };
  }

  Future<Map<String, int>> getDepartmentCounts() async {
    final db = await instance.database;
    final result = await db.rawQuery(
      "SELECT department, COUNT(*) as count FROM students WHERE is_deleted = 0 GROUP BY department",
    );
    final Map<String, int> counts = {};
    for (var row in result) {
      counts[row['department'] as String] = row['count'] as int;
    }
    return counts;
  }

  Future<Map<String, int>> getSemesterCounts() async {
    final db = await instance.database;
    final result = await db.rawQuery(
      "SELECT semester, COUNT(*) as count FROM students WHERE is_deleted = 0 GROUP BY semester",
    );
    final Map<String, int> counts = {};
    for (var row in result) {
      counts[row['semester'] as String] = row['count'] as int;
    }
    return counts;
  }

  Future<void> clearAllData() async {
    final db = await instance.database;
    await db.delete('students');
    await db.delete('sync_queue');
  }
}
