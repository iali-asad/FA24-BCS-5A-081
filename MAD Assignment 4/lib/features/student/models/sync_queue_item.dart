class SyncQueueItem {
  final int? queueId;
  final String studentId;
  final String action; // 'create', 'update', 'delete'
  final int attemptCount;
  final String? lastError;
  final String createdAt;

  SyncQueueItem({
    this.queueId,
    required this.studentId,
    required this.action,
    this.attemptCount = 0,
    this.lastError,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (queueId != null) 'id': queueId,
      'student_id': studentId,
      'action': action,
      'attempt_count': attemptCount,
      'last_error': lastError,
      'created_at': createdAt,
    };
  }

  factory SyncQueueItem.fromMap(Map<String, dynamic> map) {
    return SyncQueueItem(
      queueId: map['id'] as int?,
      studentId: map['student_id'] as String,
      action: map['action'] as String,
      attemptCount: (map['attempt_count'] as int?) ?? 0,
      lastError: map['last_error'] as String?,
      createdAt: map['created_at'] as String,
    );
  }
}
