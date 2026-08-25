import 'package:supabase_flutter/supabase_flutter.dart';

class CompetitionService {
  final _supabase = Supabase.instance.client;

  SupabaseClient get supabase => _supabase;

  // ---------------------------------------------------------
  // دالة إنشاء غرفة جديدة وتوليد رمز PIN عشوائي
  // ---------------------------------------------------------
  Future<Map<String, dynamic>?> createRoom() async {
    try {
      final String pinCode = (100000 + DateTime.now().millisecond % 900000).toString();

      final response = await _supabase.from('competition_rooms').insert({
        'pin_code': pinCode,
        'status': 'waiting',
      }).select().single();

      return response;
    } catch (e) {
      print('Error creating room: $e');
      return null;
    }
  }

  // ---------------------------------------------------------
  // دالة الاستماع لقائمة الطلاب اللحظية
  // ---------------------------------------------------------
  Stream<List<Map<String, dynamic>>> listenToParticipants(String roomId) {
    return _supabase
        .from('room_participants')
        .stream(primaryKey: ['id'])
        .eq('room_id', roomId)
        .order('joined_at', ascending: true);
  }

  // ---------------------------------------------------------
  // دالة بدء المسابقة
  // ---------------------------------------------------------
  Future<bool> startCompetition(String roomId) async {
    try {
      await _supabase
          .from('competition_rooms')
          .update({'status': 'active'})
          .eq('id', roomId);
      return true;
    } catch (e) {
      print('خطأ في تحديث الغرفة: $e');
      return false;
    }
  }

  // ---------------------------------------------------------
  // دالة لجلب أسئلة حزمة معينة من قاعدة البيانات
  // ---------------------------------------------------------
  Future<List<Map<String, dynamic>>> getLiveQuestions(String liveQuizId) async {
    try {
      final response = await _supabase
          .from('live_questions')
          .select()
          .eq('live_quiz_id', liveQuizId)
          .order('created_at', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('خطأ في جلب الأسئلة: $e');
      return [];
    }
  }

  // ---------------------------------------------------------
  // دالة لجلب معرف أول حزمة مسابقات متاحة للتجربة
  // ---------------------------------------------------------
  Future<String?> getFirstQuizId() async {
    try {
      final response = await _supabase
          .from('live_quizzes')
          .select('id')
          .limit(1)
          .maybeSingle();

      if (response != null) {
        return response['id'] as String;
      }
      return null;
    } catch (e) {
      print('Error fetching quiz id: $e');
      return null;
    }
  }

  // ---------------------------------------------------------
  // دالة لحفظ نتيجة الطالب بعد انتهاء اختباره
  // ---------------------------------------------------------
  Future<void> submitStudentScore(String roomId, String studentName, int score) async {
    try {
      await _supabase
          .from('room_participants')
          .update({'score': score})
          .eq('room_id', roomId)
          .eq('student_name', studentName);
    } catch (e) {
      print('خطأ في حفظ النتيجة: $e');
    }
  }

  // ---------------------------------------------------------
  // دالة لجلب لوحة الصدارة (الثلاثة الأوائل) للغرفة
  // ---------------------------------------------------------
  Future<List<Map<String, dynamic>>> getLeaderboard(String roomId) async {
    try {
      final response = await _supabase
          .from('room_participants')
          .select('student_name, score')
          .eq('room_id', roomId)
          .order('score', ascending: false)
          .limit(3);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('خطأ في جلب الصدارة: $e');
      return [];
    }
  }

  // ---------------------------------------------------------
  // دوال جلب تصنيفات بنك الأسئلة من Supabase
  // ---------------------------------------------------------
  Future<List<Map<String, dynamic>>> getSectors() async {
    try {
      final response = await _supabase.from('sectors').select();
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching sectors: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getColleges(String sectorId) async {
    try {
      final response = await _supabase.from('colleges').select().eq('sector_id', sectorId);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching colleges: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getLevels(String collegeId) async {
    try {
      final response = await _supabase.from('study_levels').select().eq('college_id', collegeId);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching levels: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getSubjects(String levelId) async {
    try {
      final response = await _supabase.from('subjects').select().eq('level_id', levelId);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching subjects: $e');
      return [];
    }
  }

  // ---------------------------------------------------------
  // دالة لجلب أسئلة التدريب الذاتي مع دعم تحديد عدد الأسئلة
  // ---------------------------------------------------------
  Future<List<Map<String, dynamic>>> getBankQuestions(String subjectId, {int? limit}) async {
    try {
      var query = _supabase
          .from('bank_questions')
          .select()
          .eq('subject_id', subjectId)
          .order('created_at', ascending: true);

      final response = limit != null
          ? await query.limit(limit)
          : await query;

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('خطأ في جلب أسئلة بنك التدريب: $e');
      return [];
    }
  }// ---------------------------------------------------------
  // دالة لجلب الاختبارات المؤرشفة لبنك التدريب الذاتي
  // ---------------------------------------------------------
  Future<List<Map<String, dynamic>>> getArchivedQuizzes() async {
    try {
      final response = await _supabase
          .from('live_quizzes')
          .select('id, title, description, created_at')
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('خطأ في جلب بنك الأسئلة: $e');
      return [];
    }
  }
}