import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/institution_model.dart';
import '../models/college_model.dart';
import '../models/batch_model.dart';
import '../models/course_model.dart';
import '../models/lecture_model.dart';
import '../models/question_model.dart';

class DatabaseService {
  final _supabase = Supabase.instance.client;

  // ---------------------------------------------------
  // 1. قسم المؤسسات (الجامعات / المدارس)
  // ---------------------------------------------------
  Future<List<Institution>> getInstitutions() async {
    final response = await _supabase.from('institutions').select().order('created_at');
    return response.map((json) => Institution.fromJson(json)).toList();
  }

  Future<void> addInstitution(Institution institution) async {
    await _supabase.from('institutions').insert(institution.toJson());
  }

  // ---------------------------------------------------
  // 2. قسم الكليات / الأقسام
  // ---------------------------------------------------
  Future<List<College>> getColleges(String institutionId) async {
    final response = await _supabase
        .from('colleges')
        .select()
        .eq('institution_id', institutionId)
        .order('created_at');
    return response.map((json) => College.fromJson(json)).toList();
  }

  Future<void> addCollege(College college) async {
    await _supabase.from('colleges').insert(college.toJson());
  }

  // ---------------------------------------------------
  // 3. قسم الدفعات / المستويات
  // ---------------------------------------------------
  Future<List<Batch>> getBatches(String collegeId) async {
    final response = await _supabase
        .from('batches')
        .select()
        .eq('college_id', collegeId)
        .order('created_at');
    return response.map((json) => Batch.fromJson(json)).toList();
  }

  Future<void> addBatch(Batch batch) async {
    await _supabase.from('batches').insert(batch.toJson());
  }

  // ---------------------------------------------------
  // 4. قسم المواد (Courses)
  // ---------------------------------------------------
  Future<List<Course>> getCourses(String batchId) async {
    final response = await _supabase
        .from('courses')
        .select()
        .eq('batch_id', batchId)
        .order('created_at');
    return response.map((json) => Course.fromJson(json)).toList();
  }

  Future<void> addCourse(Course course) async {
    await _supabase.from('courses').insert(course.toJson());
  }

  // ---------------------------------------------------
  // 5. قسم المحاضرات (Lectures)
  // ---------------------------------------------------
  Future<List<Lecture>> getLectures(String courseId) async {
    final response = await _supabase
        .from('lectures')
        .select()
        .eq('course_id', courseId)
        .order('order_number');
    return response.map((json) => Lecture.fromJson(json)).toList();
  }

  Future<void> addLecture(Lecture lecture) async {
    await _supabase.from('lectures').insert(lecture.toJson());
  }

  // ---------------------------------------------------
// ---------------------------------------------------
  // 6. قسم الأسئلة (Questions)
  // ---------------------------------------------------

  // جلب الأسئلة التابعة لمحاضرة معينة
  Future<List<Question>> getQuestions(String lectureId) async {
    final response = await _supabase
        .from('questions')
        .select()
        .eq('lecture_id', lectureId)
        .order('created_at');
    return response.map((json) => Question.fromJson(json)).toList();
  }

  // إضافة سؤال جديد
  Future<void> addQuestion(Question question) async {
    await _supabase.from('questions').insert(question.toJson());
  }}