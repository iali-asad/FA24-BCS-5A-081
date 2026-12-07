import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../features/student/models/student_model.dart';
import '../database/database_helper.dart';
import 'connectivity_service.dart';
import 'supabase_service.dart';

enum SyncState { idle, syncing, success, error }

class SyncResult {
  final int syncedCount;
  final int failedCount;
  final String? errorMessage;
  final DateTime timestamp;

  SyncResult({
    required this.syncedCount,
    required this.failedCount,
    this.errorMessage,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class SyncService extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final SupabaseService supabaseService;
  final ConnectivityService connectivityService;

  SyncState _state = SyncState.idle;
  String? _lastError;
  DateTime? _lastSyncTime;
  int _pendingCount = 0;
  int _syncedCount = 0;
  int _failedCount = 0;

  StreamSubscription<bool>? _connectivitySubscription;

  SyncService({
    required this.supabaseService,
    required this.connectivityService,
  }) {
    _listenToConnectivity();
    refreshSyncCounts();
  }

  SyncState get state => _state;
  String? get lastError => _lastError;
  DateTime? get lastSyncTime => _lastSyncTime;
  int get pendingCount => _pendingCount;
  int get syncedCount => _syncedCount;
  int get failedCount => _failedCount;
  bool get isSyncing => _state == SyncState.syncing;

  void _listenToConnectivity() {
    _connectivitySubscription =
        connectivityService.onConnectivityChanged.listen((isOnline) {
      if (isOnline) {
        syncPendingData();
      }
    });
  }

  Future<void> refreshSyncCounts() async {
    final counts = await _dbHelper.getSyncCounts();
    _pendingCount = counts['pending'] ?? 0;
    _syncedCount = counts['synced'] ?? 0;
    _failedCount = counts['syncing'] ?? 0;
    notifyListeners();
  }

  Future<SyncResult> syncPendingData() async {
    if (_state == SyncState.syncing) {
      return SyncResult(syncedCount: 0, failedCount: 0, errorMessage: 'Sync already in progress');
    }

    final isOnline = await connectivityService.checkCurrentStatus();
    if (!isOnline) {
      _state = SyncState.idle;
      _lastError = 'No internet connection';
      notifyListeners();
      return SyncResult(syncedCount: 0, failedCount: 0, errorMessage: 'No internet connection');
    }

    _state = SyncState.syncing;
    _lastError = null;
    notifyListeners();

    int successCount = 0;
    int failCount = 0;
    String? currentError;

    try {
      // 1. Sync local pending queue items to Supabase
      final queueItems = await _dbHelper.getSyncQueue();

      for (var item in queueItems) {
        try {
          final student = await _dbHelper.getStudentById(item.studentId);

          if (item.action == SyncAction.delete) {
            // Delete remote record
            await supabaseService.deleteStudent(item.studentId);
            // Hard delete local record after cloud delete succeeds
            await _dbHelper.hardDeleteStudent(item.studentId);
            if (item.queueId != null) {
              await _dbHelper.deleteSyncQueueItem(item.queueId!);
            }
            successCount++;
          } else if (student != null) {
            // Update local status to syncing
            await _dbHelper.updateStudent(
              student.copyWith(syncStatus: SyncStatus.syncing),
            );

            // Upsert on Supabase
            await supabaseService.upsertStudent(student);

            // Update local status to synced
            await _dbHelper.updateStudent(
              student.copyWith(
                syncStatus: SyncStatus.synced,
                lastSyncError: null,
              ),
            );

            if (item.queueId != null) {
              await _dbHelper.deleteSyncQueueItem(item.queueId!);
            }
            successCount++;
          } else {
            // Student record was already hard deleted locally
            if (item.queueId != null) {
              await _dbHelper.deleteSyncQueueItem(item.queueId!);
            }
          }
        } catch (e) {
          failCount++;
          currentError = e.toString();
          if (item.queueId != null) {
            await _dbHelper.updateSyncQueueAttempt(
              item.queueId!,
              item.attemptCount + 1,
              currentError,
            );
          }
          // Mark student as failed
          final student = await _dbHelper.getStudentById(item.studentId);
          if (student != null) {
            await _dbHelper.updateStudent(
              student.copyWith(
                syncStatus: SyncStatus.failed,
                lastSyncError: currentError,
              ),
            );
          }
        }
      }

      // 2. Fetch remote updates from Supabase and merge locally (Two-way sync)
      try {
        final remoteStudents = await supabaseService.fetchRemoteStudents();
        for (var remote in remoteStudents) {
          final local = await _dbHelper.getStudentById(remote.id);
          if (local == null) {
            // New record from cloud, save locally as synced
            await _dbHelper.insertStudent(remote);
          } else if (local.syncStatus == SyncStatus.synced) {
            // Compare timestamps for conflict resolution
            final localUpdated = DateTime.tryParse(local.updatedAt) ?? DateTime(1970);
            final remoteUpdated = DateTime.tryParse(remote.updatedAt) ?? DateTime(1970);
            if (remoteUpdated.isAfter(localUpdated)) {
              await _dbHelper.updateStudent(remote);
            }
          }
        }
      } catch (remoteError) {
        // Log remote fetch issue if any
        currentError ??= remoteError.toString();
      }

      _lastSyncTime = DateTime.now();
      _state = failCount > 0 ? SyncState.error : SyncState.success;
      _lastError = currentError;
    } catch (e) {
      _state = SyncState.error;
      _lastError = e.toString();
    } finally {
      await refreshSyncCounts();
      notifyListeners();
    }

    return SyncResult(
      syncedCount: successCount,
      failedCount: failCount,
      errorMessage: currentError,
    );
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
