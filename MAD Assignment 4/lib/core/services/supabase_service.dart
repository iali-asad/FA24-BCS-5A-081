import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/student/models/student_model.dart';
import '../constants/app_constants.dart';

class SupabaseService {
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      publishableKey: AppConstants.supabasePublishableKey,
    );
  }

  SupabaseClient get _client => Supabase.instance.client;

  Future<bool> testConnection() async {
    try {
      final response = await _client.from('students').select('id').limit(1);
      return response.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> upsertStudent(StudentModel student) async {
    final payload = student.toSupabaseJson();
    await _client.from('students').upsert(
      payload,
      onConflict: 'id',
    );
  }

  Future<void> deleteStudent(String studentId) async {
    await _client.from('students').delete().eq('id', studentId);
  }

  Future<List<StudentModel>> fetchRemoteStudents() async {
    final List<dynamic> response = await _client
        .from('students')
        .select()
        .order('created_at', ascending: false);

    return response
        .map((data) => StudentModel.fromSupabaseJson(data as Map<String, dynamic>))
        .toList();
  }
}
