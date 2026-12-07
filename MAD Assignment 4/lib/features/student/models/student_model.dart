import 'package:uuid/uuid.dart';

class SyncStatus {
  static const String pending = 'pending';
  static const String syncing = 'syncing';
  static const String synced = 'synced';
  static const String failed = 'failed';
}

class SyncAction {
  static const String create = 'create';
  static const String update = 'update';
  static const String delete = 'delete';
}

class StudentModel {
  final String id;
  final String fullName;
  final String rollNumber;
  final String registrationNumber;
  final String email;
  final String phone;
  final String gender;
  final String department;
  final String semester;
  final String session;
  final String address;
  final String dateOfBirth;
  final String admissionDate;
  final String? profileImage;
  final String syncStatus;
  final String syncAction;
  final String? lastSyncError;
  final String createdAt;
  final String updatedAt;
  final bool isDeleted;

  StudentModel({
    String? id,
    required this.fullName,
    required this.rollNumber,
    required this.registrationNumber,
    required this.email,
    required this.phone,
    required this.gender,
    required this.department,
    required this.semester,
    required this.session,
    required this.address,
    required this.dateOfBirth,
    required this.admissionDate,
    this.profileImage,
    this.syncStatus = SyncStatus.pending,
    this.syncAction = SyncAction.create,
    this.lastSyncError,
    String? createdAt,
    String? updatedAt,
    this.isDeleted = false,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now().toUtc().toIso8601String(),
        updatedAt = updatedAt ?? DateTime.now().toUtc().toIso8601String();

  StudentModel copyWith({
    String? id,
    String? fullName,
    String? rollNumber,
    String? registrationNumber,
    String? email,
    String? phone,
    String? gender,
    String? department,
    String? semester,
    String? session,
    String? address,
    String? dateOfBirth,
    String? admissionDate,
    String? profileImage,
    String? syncStatus,
    String? syncAction,
    String? lastSyncError,
    String? createdAt,
    String? updatedAt,
    bool? isDeleted,
  }) {
    return StudentModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      rollNumber: rollNumber ?? this.rollNumber,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      department: department ?? this.department,
      semester: semester ?? this.semester,
      session: session ?? this.session,
      address: address ?? this.address,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      admissionDate: admissionDate ?? this.admissionDate,
      profileImage: profileImage ?? this.profileImage,
      syncStatus: syncStatus ?? this.syncStatus,
      syncAction: syncAction ?? this.syncAction,
      lastSyncError: lastSyncError ?? this.lastSyncError,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  // SQLite Map Conversion
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'roll_number': rollNumber,
      'registration_number': registrationNumber,
      'email': email,
      'phone': phone,
      'gender': gender,
      'department': department,
      'semester': semester,
      'session': session,
      'address': address,
      'date_of_birth': dateOfBirth,
      'admission_date': admissionDate,
      'profile_image': profileImage,
      'sync_status': syncStatus,
      'sync_action': syncAction,
      'last_sync_error': lastSyncError,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      id: map['id'] as String,
      fullName: map['full_name'] as String,
      rollNumber: map['roll_number'] as String,
      registrationNumber: map['registration_number'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      gender: map['gender'] as String,
      department: map['department'] as String,
      semester: map['semester'] as String,
      session: map['session'] as String,
      address: map['address'] as String,
      dateOfBirth: map['date_of_birth'] as String,
      admissionDate: map['admission_date'] as String,
      profileImage: map['profile_image'] as String?,
      syncStatus: (map['sync_status'] as String?) ?? SyncStatus.pending,
      syncAction: (map['sync_action'] as String?) ?? SyncAction.create,
      lastSyncError: map['last_sync_error'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
      isDeleted: (map['is_deleted'] is int)
          ? (map['is_deleted'] as int) == 1
          : (map['is_deleted'] as bool? ?? false),
    );
  }

  // Supabase Json Payload (Excludes local sync fields)
  Map<String, dynamic> toSupabaseJson() {
    return {
      'id': id,
      'full_name': fullName,
      'roll_number': rollNumber,
      'registration_number': registrationNumber,
      'email': email,
      'phone': phone,
      'gender': gender,
      'department': department,
      'semester': semester,
      'session': session,
      'address': address,
      'date_of_birth': dateOfBirth,
      'admission_date': admissionDate,
      'profile_image': profileImage,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory StudentModel.fromSupabaseJson(
    Map<String, dynamic> json, {
    String syncStatus = SyncStatus.synced,
  }) {
    return StudentModel(
      id: json['id'] as String,
      fullName: json['full_name'] as String,
      rollNumber: json['roll_number'] as String,
      registrationNumber: json['registration_number'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      gender: json['gender'] as String,
      department: json['department'] as String,
      semester: json['semester'] as String,
      session: json['session'] as String,
      address: json['address'] as String,
      dateOfBirth: json['date_of_birth'] as String,
      admissionDate: json['admission_date'] as String,
      profileImage: json['profile_image'] as String?,
      syncStatus: syncStatus,
      syncAction: SyncAction.update,
      lastSyncError: null,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      isDeleted: false,
    );
  }

  // Basic Validation Logic
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final emailRegExp = RegExp(r'^[\w.-]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegExp.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone number is required';
    if (value.trim().length < 7) return 'Phone number must be at least 7 digits';
    return null;
  }
}
