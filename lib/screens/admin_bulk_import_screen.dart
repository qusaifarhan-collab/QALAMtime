import 'package:flutter/material.dart';
import '../theme/qalam_colors.dart';
import '../services/database_service.dart';
import '../models/institution_model.dart';
import '../models/college_model.dart';
import '../models/specialization_model.dart';
import '../models/batch_model.dart';
import '../models/course_model.dart';
import '../models/lecture_model.dart';

class AdminBulkImportScreen extends StatefulWidget {
  const AdminBulkImportScreen({super.key});

  @override
  State<AdminBulkImportScreen> createState() => _AdminBulkImportScreenState();
}

class _AdminBulkImportScreenState extends State<AdminBulkImportScreen> {
  final DatabaseService _dbService = DatabaseService();
  final TextEditingController _rawTextController = TextEditingController();

  Institution? _selectedInstitution;
  College? _selectedCollege;
  Specialization? _selectedSpecialization;
  Batch? _selectedBatch;
  Course? _selectedCourse;
  Lecture? _selectedLecture;

  List<Institution> _institutions = [];
  List<College> _colleges = [];
  List<Specialization> _specs = [];
  List<Batch> _batches = [];
  List<Course> _courses = [];
  List<Lecture> _lectures = [];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInstitutions();
  }

  Future<void> _loadInstitutions() async {
    final list = await _dbService.getInstitutions();
    if (mounted) setState(() => _institutions = list);
  }

  Future<void> _onInstitutionChanged(Institution? val) async {
    setState(() {
      _selectedInstitution = val;
      _selectedCollege = null; _selectedSpecialization = null;
      _selectedBatch = null; _selectedCourse = null; _selectedLecture = null;
      _colleges = []; _specs = []; _batches = []; _courses = []; _lectures = [];
    });
    if (val != null) {
      final list = await _dbService.getColleges(val.id!);
      if (mounted) setState(() => _colleges = list);
    }
  }

  Future<void> _onCollegeChanged(College? val) async {
    setState(() {
      _selectedCollege = val;
      _selectedSpecialization = null; _selectedBatch = null;
      _selectedCourse = null; _selectedLecture = null;
      _specs = []; _batches = []; _courses = []; _lectures = [];
    });
    if (val != null) {
      final list = await _dbService.getSpecializations(val.id!);
      if (mounted) setState(() => _specs = list);
    }
  }

  Future<void> _onSpecChanged(Specialization? val) async {
    setState(() {
      _selectedSpecialization = val;
      _selectedBatch = null; _selectedCourse = null; _selectedLecture = null;
      _batches = []; _courses = []; _lectures = [];
    });
    if (val != null) {
      final list = await _dbService.getBatches(val.collegeId);
      if (mounted) setState(() => _batches = list);
    }
  }

  Future<void> _onBatchChanged(Batch? val) async {
    setState(() {
      _selectedBatch = val;
      _selectedCourse = null; _selectedLecture = null;
      _courses = []; _lectures = [];
    });
    if (val != null) {
      final list = await _dbService.getCourses(val.id!);
      if (mounted) setState(() => _courses = list);
    }
  }

  Future<void> _onCourseChanged(Course? val) async {
    setState(() {
      _selectedCourse = val;
      _selectedLecture = null;
      _lectures = [];
    });
    if (val != null) {
      final list = await _dbService.getLectures(val.id!);
      if (mounted) setState(() => _lectures = list);
    }
  }

  List<Map<String, dynamic>> _parseQuestions(String rawText, String lectureId) {
    List<Map<String, dynamic>> questions = [];
    final blocks = rawText.split(RegExp(r'---+'));

    for (var block in blocks) {
      final lines = block.trim().split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
      if (lines.length < 6) continue;

      String questionText = lines[0];
      String optA = '';
      String optB = '';
      String optC = '';
      String optD = '';
      String correctLetter = 'A';

      for (var line in lines) {
        if (line.startsWith('A:') || line.startsWith('A -') || line.startsWith('أ:')) {
          optA = line.substring(2).trim();
        } else if (line.startsWith('B:') || line.startsWith('B -') || line.startsWith('ب:')) {
          optB = line.substring(2).trim();
        } else if (line.startsWith('C:') || line.startsWith('C -') || line.startsWith('ج:')) {
          optC = line.substring(2).trim();
        } else if (line.startsWith('D:') || line.startsWith('D -') || line.startsWith('د:')) {
          optD = line.substring(2).trim();
        } else if (line.toUpperCase().startsWith('ANSWER:') || line.startsWith('الاجابة:')) {
          correctLetter = line.split(':').last.trim().toUpperCase();
        }
      }

      String correctOptionValue = optA;
      if (correctLetter.contains('B') || correctLetter.contains('ب')) correctOptionValue = optB;
      if (correctLetter.contains('C') || correctLetter.contains('ج')) correctOptionValue = optC;
      if (correctLetter.contains('D') || correctLetter.contains('د')) correctOptionValue = optD;

      if (questionText.isNotEmpty && optA.isNotEmpty && optB.isNotEmpty) {
        questions.add({
          'lecture_id': lectureId,
          'question_text': questionText,
          'option_1': optA,
          'option_2': optB,
          'option_3': optC,
          'option_4': optD,
          'correct_option': correctOptionValue,
        });
      }
    }
    return questions;
  }

  Future<void> _submitBulkData() async {
    if (_selectedLecture == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إكمال الفلترة واختيار المحاضرة أولاً'), backgroundColor: Colors.orange),
      );
      return;
    }

    final rawText = _rawTextController.text.trim();
    if (rawText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء لصق الأسئلة في الحقل المخصص'), backgroundColor: Colors.orange),
      );
      return;
    }

    final parsedList = _parseQuestions(rawText, _selectedLecture!.id!);
    if (parsedList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تحليل الأسئلة، تأكد من التنسيق والفصل بـ ---'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _dbService.bulkInsertQuestions(parsedList);
      if (mounted) {
        _rawTextController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تمت إضافة ${parsedList.length} أسئلة بنجاح!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ أثناء الرفع: $e'), backgroundColor: Colors.red),
        );
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QalamColors.teal,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('الإدخال الجماعي للأسئلة', style: TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: QalamColors.cream),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: QalamColors.sand.withValues(alpha: 0.5), width: 1.5),
              ),
              child: Column(
                children: [
                  const Text('1. حدد مسار المحاضرة:', style: TextStyle(color: QalamColors.sand, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  _buildDropdown<Institution>('اختر المؤسسة...', _institutions, _selectedInstitution, _onInstitutionChanged, (i) => i.name),
                  const SizedBox(height: 10),
                  _buildDropdown<College>('اختر الكلية...', _colleges, _selectedCollege, _onCollegeChanged, (c) => c.name),
                  const SizedBox(height: 10),
                  _buildDropdown<Specialization>('اختر التخصص...', _specs, _selectedSpecialization, _onSpecChanged, (s) => s.name),
                  const SizedBox(height: 10),
                  _buildDropdown<Batch>('اختر الدفعة...', _batches, _selectedBatch, _onBatchChanged, (b) => b.name),
                  const SizedBox(height: 10),
                  _buildDropdown<Course>('اختر المادة...', _courses, _selectedCourse, _onCourseChanged, (c) => c.name),
                  const SizedBox(height: 10),
                  _buildDropdown<Lecture>('اختر المحاضرة...', _lectures, _selectedLecture, (l) => setState(() => _selectedLecture = l), (l) => l.title),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: QalamColors.sand.withValues(alpha: 0.5), width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('2. الصق نص الأسئلة هنا:', style: TextStyle(color: QalamColors.sand, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _rawTextController,
                    maxLines: 12,
                    style: const TextStyle(color: QalamColors.cream),
                    decoration: InputDecoration(
                      hintText: 'السؤال هنا...\nA: خيار 1\nB: خيار 2\nC: خيار 3\nD: خيار 4\nANSWER: A\n---\nالسؤال الثاني...',
                      hintStyle: TextStyle(color: QalamColors.cream.withValues(alpha: 0.4), fontSize: 13),
                      filled: true,
                      fillColor: QalamColors.teal.withValues(alpha: 0.5),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: QalamColors.sand)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: QalamColors.sand)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              height: 55,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: QalamColors.sand,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: _isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: QalamColors.teal, strokeWidth: 2))
                    : const Icon(Icons.cloud_upload, color: QalamColors.teal),
                label: Text(
                  _isLoading ? 'جاري التحليل والرفع...' : 'رفع كل الأسئلة دفعة واحدة',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: QalamColors.teal),
                ),
                onPressed: _isLoading ? null : _submitBulkData,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown<T>(String hint, List<T> items, T? selectedItem, void Function(T?) onChanged, String Function(T) itemLabel) {
    return DropdownButtonFormField<T>(
      value: selectedItem,
      hint: Text(hint, style: TextStyle(color: QalamColors.cream.withValues(alpha: 0.7), fontSize: 13)),
      dropdownColor: QalamColors.teal,
      icon: const Icon(Icons.arrow_drop_down, color: QalamColors.sand),
      style: const TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold, fontSize: 13),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.transparent,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: QalamColors.sand)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: QalamColors.sand)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: items.map((item) => DropdownMenuItem(value: item, child: Text(itemLabel(item)))).toList(),
      onChanged: onChanged,
    );
  }
}