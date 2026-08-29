import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math' as dart_math;
import '../theme/qalam_colors.dart';
import '../models/batch_model.dart';
import '../models/course_model.dart';
import '../models/lecture_model.dart';

class HostControlScreen extends StatefulWidget {
  const HostControlScreen({Key? key}) : super(key: key);

  @override
  State<HostControlScreen> createState() => _HostControlScreenState();
}

class _HostControlScreenState extends State<HostControlScreen> {
  final _supabase = Supabase.instance.client;
  bool _bankPrivacy = true;

  List<Batch> _batches = [];
  List<Course> _courses = [];
  List<Lecture> _lectures = [];
  List<Map<String, dynamic>> _questions = [];
  List<String> _selectedQuestionIds = [];

  Batch? _selectedBatch;
  Course? _selectedCourse;
  Lecture? _selectedLecture;

  String _sessionPin = '------';
  bool _isLoading = false;

  // متغيرات صالة الانتظار في نفس الشاشة
  bool _isRoomCreated = false;
  String? _createdRoomId;
  bool _isLaunching = false;

  @override
  void initState() {
    super.initState();
    _loadBatches();
  }

  Future<void> _loadBatches() async {
    try {
      final response = await _supabase.from('batches').select();
      if (mounted) setState(() => _batches = response.map((json) => Batch.fromJson(json)).toList());
    } catch (e) {}
  }

  Future<void> _onBatchSelected(Batch? batch) async {
    setState(() {
      _selectedBatch = batch;
      _selectedCourse = null;
      _selectedLecture = null;
      _courses = [];
      _lectures = [];
      _questions = [];
      _selectedQuestionIds = [];
    });
    if (batch != null) {
      final response = await _supabase.from('courses').select().eq('batch_id', batch.id!);
      if (mounted) setState(() => _courses = response.map((json) => Course.fromJson(json)).toList());
    }
  }

  Future<void> _onCourseSelected(Course? course) async {
    setState(() {
      _selectedCourse = course;
      _selectedLecture = null;
      _lectures = [];
      _questions = [];
      _selectedQuestionIds = [];
    });
    if (course != null) {
      final response = await _supabase.from('lectures').select().eq('course_id', course.id!);
      if (mounted) setState(() => _lectures = response.map((json) => Lecture.fromJson(json)).toList());
    }
  }

  Future<void> _onLectureSelected(Lecture? lecture) async {
    setState(() {
      _selectedLecture = lecture;
      _questions = [];
      _selectedQuestionIds = [];
    });
    if (lecture != null) {
      final response = await _supabase.from('questions').select().eq('lecture_id', lecture.id!);
      if (mounted) {
        setState(() {
          _questions = List<Map<String, dynamic>>.from(response);
          _selectedQuestionIds = _questions.map((q) => q['id'].toString()).toList();
        });
      }
    }
  }

  // إنشاء الغرفة والبقاء في نفس الشاشة
  Future<void> _createRealRoom() async {
    if (_selectedLecture == null || _selectedQuestionIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء اختيار المحاضرة وتحديد الأسئلة'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isLoading = true);
    final newPin = (100000 + dart_math.Random().nextInt(900000)).toString();

    try {
      final response = await _supabase.from('live_sessions').insert({
        'pin': newPin,
        'status': 'waiting',
        'question_ids': _selectedQuestionIds,
      }).select().single();

      // تحويل الـ id إلى String لحل مشكلة الخطأ الأحمر
      final roomId = response['id'].toString();

      setState(() {
        _sessionPin = newPin;
        _createdRoomId = roomId;
        _isRoomCreated = true; // سيتم تحديث الواجهة لعرض المنضمين
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم فتح الغرفة! بانتظار دخول الطلاب...'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ في إنشاء الغرفة: $e'), backgroundColor: Colors.red),
        );
      }
    }
    setState(() => _isLoading = false);
  }

  // إطلاق المسابقة لجميع الطلاب
  Future<void> _launchQuizToEveryone() async {
    if (_createdRoomId == null) return;

    setState(() => _isLaunching = true);
    try {
      await _supabase
          .from('live_sessions')
          .update({'status': 'active'})
          .eq('id', _createdRoomId!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إطلاق الاختبار لجميع الطلاب بنجاح! 🚀'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ أثناء إطلاق الاختبار: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLaunching = false);
    }
  }

  void _copyPin() {
    if (_sessionPin == '------') return;
    Clipboard.setData(ClipboardData(text: _sessionPin));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم نسخ رمز الغرفة: $_sessionPin'), backgroundColor: Colors.teal),
    );
  }

  void _copyDirectLink() {
    if (_sessionPin == '------') return;
    final currentUri = Uri.base;
    final directUrl = '${currentUri.origin}/#/quiz?pin=$_sessionPin';
    Clipboard.setData(ClipboardData(text: directUrl));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم نسخ رابط المسابقة المباشر!'), backgroundColor: Colors.teal),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QalamColors.teal,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: const BoxDecoration(color: QalamColors.cream, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('QALAM-Q', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                      Text('Host Control', style: TextStyle(color: Colors.white70, fontSize: 14)),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 25),
                        padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
                        decoration: const BoxDecoration(
                          color: QalamColors.cream,
                          borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              // بطاقة الـ PIN المتصل (ستبقى ظاهرة دائماً)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(color: QalamColors.sand, borderRadius: BorderRadius.circular(16)),
                                child: Column(
                                  children: [
                                    const Text('SESSION PIN', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 13)),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                      decoration: BoxDecoration(border: Border.all(color: Colors.white54, width: 2), borderRadius: BorderRadius.circular(12)),
                                      child: Text(
                                        _sessionPin,
                                        style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: QalamColors.teal, letterSpacing: 6),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    if (_sessionPin != '------')
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          ElevatedButton.icon(
                                            style: ElevatedButton.styleFrom(backgroundColor: QalamColors.teal, foregroundColor: Colors.white),
                                            onPressed: _copyPin,
                                            icon: const Icon(Icons.copy, size: 16),
                                            label: const Text('نسخ الرمز'),
                                          ),
                                          const SizedBox(width: 10),
                                          ElevatedButton.icon(
                                            style: ElevatedButton.styleFrom(backgroundColor: QalamColors.teal, foregroundColor: Colors.white),
                                            onPressed: _copyDirectLink,
                                            icon: const Icon(Icons.link, size: 16),
                                            label: const Text('نسخ الرابط'),
                                          ),
                                        ],
                                      ),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.circle, color: _isRoomCreated ? Colors.green : Colors.red, size: 12),
                                        const SizedBox(width: 8),
                                        Text(_isRoomCreated ? 'LIVE STATUS • Waiting for students' : 'LIVE STATUS • Ready', style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 13)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 25),

                              // ==========================================
                              // حالة 1: الغرفة لم تُنشأ بعد (عرض إعدادات الاختبار)
                              // ==========================================
                              if (!_isRoomCreated) ...[
                                _buildDropdown<Batch>('Select Batch', 'Choose a Batch...', Icons.school_outlined, _batches, _selectedBatch, _onBatchSelected, (b) => b.name),
                                _buildDropdown<Course>('Select Subject', 'Choose a Subject...', Icons.menu_book_outlined, _courses, _selectedCourse, _onCourseSelected, (c) => c.name),
                                _buildDropdown<Lecture>('Select Lectures', 'Choose Lectures...', Icons.play_lesson_outlined, _lectures, _selectedLecture, _onLectureSelected, (l) => l.title),
                                const SizedBox(height: 15),

                                if (_selectedLecture != null && _questions.isNotEmpty)
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 20),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(border: Border.all(color: QalamColors.teal, width: 1), borderRadius: BorderRadius.circular(12)),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Select Questions (${_selectedQuestionIds.length}/${_questions.length}):', style: const TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal, fontSize: 14)),
                                        const SizedBox(height: 8),
                                        ListView.builder(
                                          shrinkWrap: true,
                                          physics: const NeverScrollableScrollPhysics(),
                                          itemCount: _questions.length,
                                          itemBuilder: (context, index) {
                                            final qId = _questions[index]['id'].toString();
                                            return CheckboxListTile(
                                              contentPadding: EdgeInsets.zero,
                                              activeColor: QalamColors.teal,
                                              title: Text(_questions[index]['question_text'] ?? '', style: const TextStyle(fontSize: 13, color: QalamColors.teal), maxLines: 2),
                                              value: _selectedQuestionIds.contains(qId),
                                              onChanged: (val) {
                                                setState(() {
                                                  if (val == true) _selectedQuestionIds.add(qId);
                                                  else _selectedQuestionIds.remove(qId);
                                                });
                                              },
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),

                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: QalamColors.sand,
                                      foregroundColor: QalamColors.teal,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    icon: _isLoading
                                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: QalamColors.teal, strokeWidth: 2))
                                        : const Icon(Icons.play_arrow_outlined, size: 28),
                                    label: const Text('إنشاء الغرفة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    onPressed: _isLoading ? null : _createRealRoom,
                                  ),
                                ),
                              ]
                              // ==========================================
                              // حالة 2: الغرفة مُنشأة (عرض الطلاب المنضمين وزر بدء الاختبار)
                              // ==========================================
                              else ...[
                                const Text('الطلاب المنضمون للغرفة:', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 18)),
                                const SizedBox(height: 10),

                                StreamBuilder<List<Map<String, dynamic>>>(
                                    stream: _supabase.from('room_participants').stream(primaryKey: ['id']).eq('room_id', _createdRoomId!),
                                    builder: (context, snapshot) {
                                      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: QalamColors.teal));

                                      final participants = snapshot.data!;
                                      return Column(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                                            decoration: BoxDecoration(color: QalamColors.teal.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                                            child: Text('العدد الإجمالي: ${participants.length}', style: const TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal, fontSize: 16)),
                                          ),
                                          const SizedBox(height: 10),
                                          if (participants.isEmpty)
                                            const Padding(
                                              padding: EdgeInsets.all(20.0),
                                              child: Text('في انتظار دخول الطلاب...', style: TextStyle(color: Colors.grey, fontSize: 16)),
                                            )
                                          else
                                            ListView.builder(
                                                shrinkWrap: true,
                                                physics: const NeverScrollableScrollPhysics(),
                                                itemCount: participants.length,
                                                itemBuilder: (context, index) {
                                                  return Card(
                                                    color: Colors.white,
                                                    elevation: 1,
                                                    margin: const EdgeInsets.symmetric(vertical: 4),
                                                    child: ListTile(
                                                      leading: const CircleAvatar(backgroundColor: QalamColors.teal, child: Icon(Icons.person, color: Colors.white)),
                                                      title: Text(participants[index]['student_name'] ?? 'مجهول', style: const TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal)),
                                                    ),
                                                  );
                                                }
                                            )
                                        ],
                                      );
                                    }
                                ),

                                const SizedBox(height: 25),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: QalamColors.teal,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 18),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    onPressed: _isLaunching ? null : _launchQuizToEveryone,
                                    icon: _isLaunching
                                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                        : const Icon(Icons.rocket_launch, size: 28),
                                    label: const Text('بدء الاختبار للجميع', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          decoration: BoxDecoration(color: QalamColors.sand, borderRadius: BorderRadius.circular(8)),
                          child: const Text('Configuration', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown<T>(String label, String hint, IconData icon, List<T> items, T? value, void Function(T?) onChanged, String Function(T) labelBuilder) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: QalamColors.teal),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 0),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: QalamColors.teal, width: 1))),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                isExpanded: true,
                hint: Text(hint, style: const TextStyle(color: QalamColors.teal, fontSize: 15)),
                value: value,
                icon: const Icon(Icons.keyboard_arrow_down, color: QalamColors.teal),
                items: items.map((i) => DropdownMenuItem(value: i, child: Text(labelBuilder(i)))).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}