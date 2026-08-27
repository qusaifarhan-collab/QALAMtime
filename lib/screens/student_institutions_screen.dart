import 'package:flutter/material.dart';
import '../theme/qalam_colors.dart';
import '../services/database_service.dart';
import '../models/institution_model.dart';
import '../models/college_model.dart';
import '../models/specialization_model.dart';
import '../models/batch_model.dart';
import '../models/course_model.dart';
import '../models/lecture_model.dart';
import 'quiz_screen.dart';

class StudentInstitutionsScreen extends StatefulWidget {
  const StudentInstitutionsScreen({super.key});

  @override
  State<StudentInstitutionsScreen> createState() => _StudentInstitutionsScreenState();
}

class _StudentInstitutionsScreenState extends State<StudentInstitutionsScreen> {
  final DatabaseService _dbService = DatabaseService();

  Institution? _selectedInstitution;
  College? _selectedCollege;
  Specialization? _selectedSpecialization;
  Batch? _selectedBatch;
  Course? _selectedCourse;
  Lecture? _selectedLecture; // إضافة اختيار المحاضرة

  List<Institution> _institutions = [];
  List<College> _colleges = [];
  List<Specialization> _specs = [];
  List<Batch> _batches = [];
  List<Course> _courses = [];
  List<Lecture> _lectures = [];

  bool _isLoading = true;
  int _availableQuestions = 0;
  int _questionCountToTake = 10;
  bool _isTimed = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    try {
      _institutions = await _dbService.getInstitutions();
    } catch (e) {
      print(e);
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _onInstitutionChanged(Institution? inst) async {
    setState(() {
      _selectedInstitution = inst;
      _selectedCollege = null; _selectedSpecialization = null; _selectedBatch = null; _selectedCourse = null; _selectedLecture = null;
      _colleges = []; _specs = []; _batches = []; _courses = []; _lectures = []; _availableQuestions = 0;
    });
    if (inst != null) {
      _colleges = await _dbService.getColleges(inst.id!);
      setState(() {});
    }
  }

  Future<void> _onCollegeChanged(College? col) async {
    setState(() {
      _selectedCollege = col;
      _selectedSpecialization = null; _selectedBatch = null; _selectedCourse = null; _selectedLecture = null;
      _specs = []; _batches = []; _courses = []; _lectures = []; _availableQuestions = 0;
    });
    if (col != null) {
      _specs = await _dbService.getSpecializations(col.id!);
      setState(() {});
    }
  }

  Future<void> _onSpecializationChanged(Specialization? spec) async {
    setState(() {
      _selectedSpecialization = spec;
      _selectedBatch = null; _selectedCourse = null; _selectedLecture = null;
      _batches = []; _courses = []; _lectures = []; _availableQuestions = 0;
    });
    if (spec != null) {
      _batches = await _dbService.getBatches(spec.collegeId);
      setState(() {});
    }
  }

  Future<void> _onBatchChanged(Batch? batch) async {
    setState(() {
      _selectedBatch = batch;
      _selectedCourse = null; _selectedLecture = null;
      _courses = []; _lectures = []; _availableQuestions = 0;
    });
    if (batch != null) {
      _courses = await _dbService.getCourses(batch.id!);
      setState(() {});
    }
  }

  Future<void> _onCourseChanged(Course? course) async {
    setState(() {
      _selectedCourse = course;
      _selectedLecture = null;
      _lectures = []; _availableQuestions = 0;
      _isLoading = true;
    });
    if (course != null) {
      _lectures = await _dbService.getLectures(course.id!);
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _onLectureChanged(Lecture? lecture) async {
    setState(() {
      _selectedLecture = lecture;
      _isLoading = true;
    });
    if (lecture != null) {
      // جلب الأسئلة المرتبطة بالمحاضرة
      final qs = await _dbService.getQuestions(lecture.id!);
      setState(() {
        _availableQuestions = qs.length;
        _questionCountToTake = _availableQuestions > 10 ? 10 : (_availableQuestions == 0 ? 5 : _availableQuestions);
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QalamColors.teal,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('QALAM-Q', style: TextStyle(color: QalamColors.cream)), // تغيير العنوان هنا
        centerTitle: true,
      ),
      body: _isLoading && _institutions.isEmpty
          ? const Center(child: CircularProgressIndicator(color: QalamColors.sand))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800), // تقييد العرض لعدم تمطط الواجهة
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: QalamColors.teal.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: QalamColors.sand.withValues(alpha: 0.5)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.filter_list, color: QalamColors.sand),
                      SizedBox(width: 10),
                      Text('اختر مسار الأسئلة والتدريب', style: TextStyle(color: QalamColors.cream, fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: QalamColors.teal.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: QalamColors.sand, width: 1.5),
                  ),
                  child: Column(
                    children: [
                      _buildDropdown<Institution>('اختر المؤسسة / الجامعة', _institutions, _selectedInstitution, _onInstitutionChanged, (i) => i.name, Icons.school),
                      _buildDropdown<College>('اختر الكلية', _colleges, _selectedCollege, _onCollegeChanged, (c) => c.name, Icons.business),
                      _buildDropdown<Specialization>('اختر التخصص', _specs, _selectedSpecialization, _onSpecializationChanged, (s) => s.name, Icons.medical_services),
                      _buildDropdown<Batch>('اختر الدفعة / المستوى', _batches, _selectedBatch, _onBatchChanged, (b) => b.name, Icons.people),
                      _buildDropdown<Course>('اختر المادة الدراسية', _courses, _selectedCourse, _onCourseChanged, (c) => c.name, Icons.book),
                      _buildDropdown<Lecture>('اختر المحاضرة', _lectures, _selectedLecture, _onLectureChanged, (l) => l.title, Icons.play_lesson),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                if (_selectedLecture != null && !_isLoading) ...[
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: QalamColors.cream,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: QalamColors.sand, width: 2),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'الأسئلة المتاحة في البنك: $_availableQuestions سؤال',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: QalamColors.teal),
                        ),
                        const Divider(color: QalamColors.sand, height: 25, thickness: 1.5),

                        if (_availableQuestions == 0)
                          const Text('المشرف لم يضف أسئلة لهذه المادة بعد.', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))
                        else ...[
                          const Text('حدد نظام الاختبار:', style: TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal)),
                          Row(
                            children: [
                              Expanded(
                                child: RadioListTile<bool>(
                                  title: const Text('تدريب حُر', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: QalamColors.teal)),
                                  value: false,
                                  groupValue: _isTimed,
                                  activeColor: QalamColors.teal,
                                  onChanged: (val) => setState(() => _isTimed = val!),
                                ),
                              ),
                              Expanded(
                                child: RadioListTile<bool>(
                                  title: const Text('محاكاة (بوقت)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: QalamColors.teal)),
                                  value: true,
                                  groupValue: _isTimed,
                                  activeColor: QalamColors.teal,
                                  onChanged: (val) => setState(() => _isTimed = val!),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),
                          Slider(
                            value: _questionCountToTake.toDouble(),
                            min: 5,
                            max: _availableQuestions < 5 ? 5 : _availableQuestions.toDouble(),
                            divisions: _availableQuestions > 0 ? _availableQuestions : 1,
                            activeColor: QalamColors.teal,
                            inactiveColor: QalamColors.sand,
                            label: _questionCountToTake.toString(),
                            onChanged: (val) => setState(() => _questionCountToTake = val.toInt()),
                          ),
                          Text('$_questionCountToTake سؤالاً', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: QalamColors.teal)),
                        ]
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),

                  if (_availableQuestions > 0)
                    SizedBox(
                      height: 55,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: QalamColors.sand,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        icon: const Icon(Icons.rocket_launch, color: QalamColors.teal),
                        label: const Text('انطلق لجلسة التدريب', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: QalamColors.teal)),
                        onPressed: () {
                          String isTimedStr = _isTimed ? "1" : "0";
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => QuizScreen(
                                roomId: 'bank_${_selectedLecture!.id}_${_questionCountToTake}_$isTimedStr', // تمرير ID المحاضرة
                                studentName: 'طالب قلم',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>(String hint, List<T> items, T? selectedItem, void Function(T?) onChanged, String Function(T) itemLabel, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: DropdownButtonFormField<T>(
        value: selectedItem,
        hint: Row(
          children: [
            Icon(icon, color: QalamColors.sand, size: 20),
            const SizedBox(width: 10),
            Text(hint, style: TextStyle(color: QalamColors.cream.withValues(alpha: 0.8), fontSize: 14)),
          ],
        ),
        dropdownColor: QalamColors.teal,
        style: const TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold, fontSize: 15),
        decoration: InputDecoration(
          filled: true,
          fillColor: QalamColors.cream.withValues(alpha: 0.1),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: QalamColors.sand)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: QalamColors.sand)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        items: items.map((T item) {
          return DropdownMenuItem<T>(
            value: item,
            child: Text(itemLabel(item), style: const TextStyle(color: QalamColors.cream)),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }
}