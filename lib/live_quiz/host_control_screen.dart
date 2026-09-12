import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math' as dart_math;
import '../theme/qalam_colors.dart';
import '../models/batch_model.dart';
import '../models/course_model.dart';
import '../models/lecture_model.dart';

class HostControlScreen extends StatefulWidget {
  const HostControlScreen({super.key});
  @override
  State<HostControlScreen> createState() => _HostControlScreenState();
}

class _HostControlScreenState extends State<HostControlScreen> {
  final _supabase = Supabase.instance.client;
  List<Batch> _batches = [];
  List<Course> _courses = [];
  List<Lecture> _lectures = [];
  List<Map<String, dynamic>> _questions = [];

  Batch? _selectedBatch;
  Course? _selectedCourse;
  Lecture? _selectedLecture;
  List<String> _selectedQuestionIds = [];

  bool _isLoading = true;
  String _sessionPin = '--- ---';

  @override
  void initState() {
    super.initState();
    _loadAllBatches();
  }

  Future<void> _loadAllBatches() async {
    setState(() => _isLoading = true);
    try {
      final response = await _supabase.from('batches').select();
      if (mounted) setState(() { _batches = response.map((json) => Batch.fromJson(json)).toList(); _isLoading = false; });
    } catch (e) { if (mounted) setState(() => _isLoading = false); }
  }

  Future<void> _onBatchSelected(Batch? batch) async {
    setState(() { _selectedBatch = batch; _selectedCourse = null; _selectedLecture = null; _courses = []; _lectures = []; _questions = []; _selectedQuestionIds = []; });
    if (batch != null) {
      final response = await _supabase.from('courses').select().eq('batch_id', batch.id!);
      if (mounted) setState(() => _courses = response.map((json) => Course.fromJson(json)).toList());
    }
  }

  Future<void> _onCourseSelected(Course? course) async {
    setState(() { _selectedCourse = course; _selectedLecture = null; _lectures = []; _questions = []; _selectedQuestionIds = []; });
    if (course != null) {
      final response = await _supabase.from('lectures').select().eq('course_id', course.id!);
      if (mounted) setState(() => _lectures = response.map((json) => Lecture.fromJson(json)).toList());
    }
  }

  Future<void> _onLectureSelected(Lecture? lecture) async {
    setState(() { _selectedLecture = lecture; _questions = []; _selectedQuestionIds = []; _isLoading = true; });
    if (lecture != null) {
      final response = await _supabase.from('questions').select().eq('lecture_id', lecture.id!);
      if (mounted) setState(() {
        _questions = List<Map<String, dynamic>>.from(response);
        _selectedQuestionIds = _questions.map((q) => q['id'].toString()).toList();
      });
    }
    setState(() => _isLoading = false);
  }

  Future<void> _createRealRoom() async {
    if (_selectedLecture == null || _selectedQuestionIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختر المحاضرة وحدد سؤالاً واحداً على الأقل'), backgroundColor: Colors.orange));
      return;
    }
    setState(() => _isLoading = true);
    final newPin = (100000 + dart_math.Random().nextInt(900000)).toString();

    // جلب إيميل المشرف الحالي
    final currentEmail = _supabase.auth.currentUser?.email ?? 'مشرف غير معروف';

    try {
      await _supabase.from('live_sessions').insert({
        'pin': newPin,
        'status': 'waiting',
        'question_ids': _selectedQuestionIds,
        'host_email': currentEmail, // 💡 تمت إضافة إيميل المشرف
        'course_name': _selectedCourse?.name ?? 'غير محدد', // 💡 تمت إضافة اسم المادة
      });
      setState(() => _sessionPin = '${newPin.substring(0, 3)} ${newPin.substring(3, 6)}');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم فتح الغرفة! رمز الدخول: $newPin'), backgroundColor: Colors.green));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('خطأ في إنشاء الغرفة'), backgroundColor: Colors.red));
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QalamColors.teal,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('إدارة المسابقة المباشرة', style: TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: QalamColors.cream),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // التصميم الكريمي الأنيق للـ PIN
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: QalamColors.cream,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))],
              ),
              child: Column(
                children: [
                  const Text('SESSION PIN', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, letterSpacing: 3)),
                  const SizedBox(height: 15),
                  Text(_sessionPin, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: QalamColors.teal, letterSpacing: 4)),
                  const Divider(color: QalamColors.sand, height: 30, thickness: 1.5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.fiber_manual_record, color: Colors.red, size: 16),
                      const SizedBox(width: 8),
                      Text('جاهز لاستقبال الطلاب', style: TextStyle(color: QalamColors.teal.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // الفلاتر الشفافة
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: QalamColors.sand.withOpacity(0.5), width: 1.5),
              ),
              child: Column(
                children: [
                  _buildDropdown<Batch>('اختر الدفعة...', _batches, _selectedBatch, _onBatchSelected, (b) => b.name),
                  const SizedBox(height: 15),
                  _buildDropdown<Course>('اختر المادة...', _courses, _selectedCourse, _onCourseSelected, (c) => c.name),
                  const SizedBox(height: 15),
                  _buildDropdown<Lecture>('اختر المحاضرة...', _lectures, _selectedLecture, _onLectureSelected, (l) => l.title),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // تحديد الأسئلة
            if (_selectedLecture != null && _questions.isNotEmpty)
              Container(
                decoration: BoxDecoration(color: QalamColors.teal.withOpacity(0.3), borderRadius: BorderRadius.circular(15), border: Border.all(color: QalamColors.sand.withOpacity(0.5))),
                child: ListView.separated(
                  shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  itemCount: _questions.length,
                  separatorBuilder: (c, i) => const Divider(color: QalamColors.sand, height: 1),
                  itemBuilder: (c, i) {
                    final qId = _questions[i]['id'].toString();
                    return CheckboxListTile(
                      activeColor: QalamColors.sand, checkColor: QalamColors.teal,
                      title: Text(_questions[i]['question_text'] ?? '', style: const TextStyle(color: QalamColors.cream, fontSize: 14)),
                      value: _selectedQuestionIds.contains(qId),
                      onChanged: (bool? val) { setState(() { val == true ? _selectedQuestionIds.add(qId) : _selectedQuestionIds.remove(qId); }); },
                    );
                  },
                ),
              ),
            const SizedBox(height: 25),

            SizedBox(
              height: 55,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: QalamColors.sand, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                icon: _isLoading ? const CircularProgressIndicator(color: QalamColors.teal) : const Icon(Icons.rocket_launch, color: QalamColors.teal),
                label: const Text('توليد الغرفة وبدء المسابقة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: QalamColors.teal)),
                onPressed: _isLoading ? null : _createRealRoom,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown<T>(String hint, List<T> items, T? selected, void Function(T?) onChanged, String Function(T) label) {
    return DropdownButtonFormField<T>(
      value: selected, hint: Text(hint, style: TextStyle(color: QalamColors.cream.withOpacity(0.7))),
      dropdownColor: QalamColors.teal, icon: const Icon(Icons.arrow_drop_down, color: QalamColors.sand),
      style: const TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        filled: true, fillColor: Colors.transparent,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: QalamColors.sand)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: QalamColors.sand)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      items: items.map((i) => DropdownMenuItem(value: i, child: Text(label(i)))).toList(), onChanged: onChanged,
    );
  }
}