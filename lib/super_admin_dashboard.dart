import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'academic_structure_screen.dart';
import 'general_education_structure_screen.dart';
import 'theme/qalam_colors.dart';

class SuperAdminDashboard extends StatefulWidget {
  const SuperAdminDashboard({super.key});

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {
  final _supabase = Supabase.instance.client;
  final _picker = ImagePicker();

  int _currentIndex = 0;
  bool _isLoading = false;

  bool _isUploadingImage = false;

  int _totalAdmins = 0;
  int _totalUniversities = 0;
  int _totalLiveSessions = 0;
  int _totalGeneralTracks = 0;

  List<Map<String, dynamic>> _adminsList = [];
  List<Map<String, dynamic>> _researchList = [];
  List<Map<String, dynamic>> _questionsList = [];

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    try {
      await Future.wait([
        _fetchStats(),
        _fetchAdmins(),
        _fetchResearchGuide(),
        _fetchQuestions(),
      ]);
    } catch (e) {
      _showMessage('حدث خطأ أثناء تحميل البيانات: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchStats() async {
    final adminsRes = await _supabase.from('authorized_roles').select('id');
    final univRes = await _supabase.from('universities').select('id');
    final sessionsRes = await _supabase.from('live_sessions').select('id');

    int tracksCount = 0;
    try {
      final tracksRes = await _supabase.from('general_tracks').select('id');
      tracksCount = tracksRes.length;
    } catch (_) {}

    if (mounted) {
      setState(() {
        _totalAdmins = adminsRes.length;
        _totalUniversities = univRes.length;
        _totalLiveSessions = sessionsRes.length;
        _totalGeneralTracks = tracksCount;
      });
    }
  }

  Future<void> _fetchAdmins() async {
    final res = await _supabase.from('authorized_roles').select().order('created_at', ascending: false);
    if (mounted) setState(() => _adminsList = List<Map<String, dynamic>>.from(res));
  }

  Future<void> _fetchResearchGuide() async {
    try {
      final res = await _supabase.from('research_guide').select().order('created_at', ascending: true);
      if (mounted) setState(() => _researchList = List<Map<String, dynamic>>.from(res));
    } catch (e) {}
  }

  Future<void> _fetchQuestions() async {
    try {
      final res = await _supabase.from('academic_questions').select().order('created_at', ascending: false);
      if (mounted) setState(() => _questionsList = List<Map<String, dynamic>>.from(res));
    } catch (e) {}
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  String _scopeLabel(String? scope) {
    switch (scope) {
      case 'all': return 'جميع الأقسام';
      case 'university': return 'جامعي فقط';
      case 'general_education': return 'تعليم عام وقبول فقط';
      default: return scope ?? 'غير محدد';
    }
  }

  void _showAdminDialog({Map<String, dynamic>? admin}) {
    final emailController = TextEditingController(text: admin?['email'] ?? '');
    final passwordController = TextEditingController(text: admin?['password'] ?? '');
    String selectedRole = admin?['role'] ?? 'admin';
    String selectedScope = admin?['scope'] ?? 'university';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: QalamColors.cream,
          title: Text(
            admin == null ? 'إضافة مشرف جديد' : 'تعديل بيانات المشرف',
            style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: emailController, decoration: const InputDecoration(labelText: 'البريد الإلكتروني')),
                const SizedBox(height: 10),
                TextField(controller: passwordController, decoration: const InputDecoration(labelText: 'كلمة المرور')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  decoration: const InputDecoration(labelText: 'الصلاحية'),
                  items: const [
                    DropdownMenuItem(value: 'admin', child: Text('مشرف')),
                    DropdownMenuItem(value: 'super_admin', child: Text('مدير عام النظام')),
                  ],
                  onChanged: (val) {
                    setDialogState(() {
                      selectedRole = val!;
                      if (selectedRole == 'super_admin') selectedScope = 'all';
                    });
                  },
                ),
                if (selectedRole == 'admin') ...[
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: selectedScope,
                    decoration: const InputDecoration(labelText: 'مجال الإشراف'),
                    items: const [
                      DropdownMenuItem(value: 'university', child: Text('جامعي فقط')),
                      DropdownMenuItem(value: 'general_education', child: Text('تعليم عام وقبول فقط')),
                    ],
                    onChanged: (val) => setDialogState(() => selectedScope = val!),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: QalamColors.teal),
              onPressed: () async {
                Navigator.pop(context);
                setState(() => _isLoading = true);
                final scope = selectedRole == 'super_admin' ? 'all' : selectedScope;
                try {
                  if (admin == null) {
                    await _supabase.from('authorized_roles').insert({
                      'email': emailController.text.trim(),
                      'password': passwordController.text.trim(),
                      'role': selectedRole,
                      'scope': scope,
                    });
                    _showMessage('تمت إضافة المشرف بنجاح');
                  } else {
                    await _supabase.from('authorized_roles').update({
                      'email': emailController.text.trim(),
                      'password': passwordController.text.trim(),
                      'role': selectedRole,
                      'scope': scope,
                    }).eq('id', admin['id']);
                    _showMessage('تم تعديل بيانات المشرف بنجاح');
                  }
                  _loadAllData();
                } catch (e) {
                  _showMessage('خطأ: $e', isError: true);
                }
              },
              child: const Text('حفظ', style: TextStyle(color: QalamColors.cream)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteAdmin(String id) async {
    setState(() => _isLoading = true);
    try {
      await _supabase.from('authorized_roles').delete().eq('id', id);
      _showMessage('تم حذف المشرف بنجاح');
      _loadAllData();
    } catch (e) {
      _showMessage('خطأ أثناء الحذف: $e', isError: true);
      setState(() => _isLoading = false);
    }
  }

  void _showResearchEditorDialog({Map<String, dynamic>? article}) {
    final titleController = TextEditingController(text: article?['title'] ?? '');
    final contentController = TextEditingController(text: article?['content'] ?? '');
    final questionsController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: QalamColors.cream,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            article == null ? 'إضافة محاضرة / مقال جديد' : 'تعديل المحاضرة',
            style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'عنوان المحاضرة', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 15),

                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: QalamColors.sand.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: QalamColors.sand),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: QalamColors.teal,
                              foregroundColor: Colors.white,
                              elevation: 0,
                            ),
                            onPressed: _isUploadingImage
                                ? null
                                : () => _pickAndInsertImage(contentController, setDialogState),
                            icon: _isUploadingImage
                                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Icon(Icons.add_photo_alternate, size: 18),
                            label: Text(_isUploadingImage ? 'جاري الرفع...' : 'إدراج صورة'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  TextField(
                    controller: contentController,
                    maxLines: 12,
                    decoration: const InputDecoration(
                      labelText: 'نص المحاضرة (يدعم النجمات والتنسيق)',
                      hintText: 'ضع المؤشر هنا، ثم اضغط على زر إدراج صورة بالأعلى.',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Divider(thickness: 2, color: QalamColors.sand),
                  const SizedBox(height: 10),
                  const Row(
                    children: [
                      Icon(Icons.quiz, color: QalamColors.teal),
                      SizedBox(width: 8),
                      Text('أسئلة المحاضرة (اختياري)', style: TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text('الصق الأسئلة بالكمية هنا مفصولة بـ ---. سيتم إضافتها تلقائياً.',
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: questionsController,
                    maxLines: 6,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      hintText: 'Q: السؤال... \nA: خيار \nB: خيار \nC: خيار \nD: خيار \nCORRECT: A\n---',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: _isUploadingImage ? null : () => Navigator.pop(context),
                child: const Text('إلغاء', style: TextStyle(color: Colors.red))
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: QalamColors.teal),
              onPressed: _isUploadingImage ? null : () async {
                if (titleController.text.trim().isEmpty || contentController.text.trim().isEmpty) {
                  _showMessage('الرجاء إدخال العنوان والنص', isError: true);
                  return;
                }
                Navigator.pop(context);
                setState(() => _isLoading = true);

                try {
                  dynamic targetLectureId;

                  if (article == null) {
                    final response = await _supabase.from('research_guide').insert({
                      'title': titleController.text.trim(),
                      'content': contentController.text.trim(),
                    }).select();

                    targetLectureId = response[0]['id'];
                  } else {
                    await _supabase.from('research_guide').update({
                      'title': titleController.text.trim(),
                      'content': contentController.text.trim(),
                    }).eq('id', article['id']);

                    targetLectureId = article['id'];
                  }

                  final questionsText = questionsController.text.trim();
                  if (questionsText.isNotEmpty) {
                    final parsedQuestions = _parseBulkQuestions(questionsText, targetLectureId);

                    if (parsedQuestions.isNotEmpty) {
                      await _supabase.from('research_quiz_questions').insert(parsedQuestions);
                      _showMessage('تم حفظ المحاضرة وإضافة ${parsedQuestions.length} سؤال بنجاح');
                    } else {
                      _showMessage('تم حفظ المحاضرة، لكن التنسيق الخاص بالأسئلة غير صحيح.', isError: true);
                    }
                  } else {
                    _showMessage(article == null ? 'تمت إضافة المحاضرة بنجاح' : 'تم التعديل بنجاح');
                  }

                  _loadAllData();

                } catch (e) {
                  _showMessage('الخطأ: $e', isError: true);
                  setState(() => _isLoading = false);
                }
              },
              child: const Text('حفظ ونشر', style: TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndInsertImage(TextEditingController controller, StateSetter setDialogState) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile == null) return;

      setDialogState(() => _isUploadingImage = true);

      final bytes = await pickedFile.readAsBytes();
      final originalImage = img.decodeImage(bytes);
      if (originalImage == null) throw 'تعذر معالجة ملف الصورة';

      final resized = img.copyResize(originalImage, width: 800);
      final compressedBytes = Uint8List.fromList(img.encodeJpg(resized, quality: 60));

      final fileName = 'img_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await _supabase.storage.from('research_images').uploadBinary(fileName, compressedBytes);
      final publicUrl = _supabase.storage.from('research_images').getPublicUrl(fileName);

      final markdownImage = '\n\n![صورة توضيحية]($publicUrl)\n\n';
      final text = controller.text;
      final selection = controller.selection;

      int insertIndex = selection.baseOffset;
      if (insertIndex < 0) {
        insertIndex = text.length;
      }

      final newText = text.replaceRange(insertIndex, insertIndex, markdownImage);

      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: insertIndex + markdownImage.length),
      );

      _showMessage('تمت إضافة الصورة بنجاح!');
    } catch (e) {
      _showMessage('فشل إضافة الصورة: $e', isError: true);
    } finally {
      setDialogState(() => _isUploadingImage = false);
    }
  }

  Future<void> _deleteArticle(String id) async {
    setState(() => _isLoading = true);
    try {
      await _supabase.from('research_guide').delete().eq('id', id);
      _showMessage('تم الحذف بنجاح');
      _loadAllData();
    } catch (e) {
      _showMessage('خطأ أثناء الحذف: $e', isError: true);
      setState(() => _isLoading = false);
    }
  }

  void _showQuestionEditorDialog({Map<String, dynamic>? question}) {
    final questionController = TextEditingController(text: question?['question_text'] ?? '');
    final optAController = TextEditingController(text: question?['option_a'] ?? '');
    final optBController = TextEditingController(text: question?['option_b'] ?? '');
    final optCController = TextEditingController(text: question?['option_c'] ?? '');
    final optDController = TextEditingController(text: question?['option_d'] ?? '');
    final explanationController = TextEditingController(text: question?['explanation'] ?? '');

    String correctAnswer = question?['correct_answer'] ?? 'A';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: QalamColors.cream,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            question == null ? 'إضافة سؤال جديد (فردي)' : 'تعديل السؤال',
            style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: questionController,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'نص السؤال', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: optAController, decoration: const InputDecoration(labelText: 'الخيار A', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: optBController, decoration: const InputDecoration(labelText: 'الخيار B', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: optCController, decoration: const InputDecoration(labelText: 'الخيار C', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: optDController, decoration: const InputDecoration(labelText: 'الخيار D', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: correctAnswer,
                    decoration: const InputDecoration(labelText: 'الإجابة الصحيحة', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'A', child: Text('الخيار A')),
                      DropdownMenuItem(value: 'B', child: Text('الخيار B')),
                      DropdownMenuItem(value: 'C', child: Text('الخيار C')),
                      DropdownMenuItem(value: 'D', child: Text('الخيار D')),
                    ],
                    onChanged: (val) => setDialogState(() => correctAnswer = val!),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: explanationController,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'الشرح التوضيحي (اختياري)', border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.red))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: QalamColors.teal),
              onPressed: () async {
                if (questionController.text.trim().isEmpty) {
                  _showMessage('الرجاء إدخال نص السؤال', isError: true);
                  return;
                }
                Navigator.pop(context);
                setState(() => _isLoading = true);

                final questionData = {
                  'question_text': questionController.text.trim(),
                  'option_a': optAController.text.trim(),
                  'option_b': optBController.text.trim(),
                  'option_c': optCController.text.trim(),
                  'option_d': optDController.text.trim(),
                  'correct_answer': correctAnswer,
                  'explanation': explanationController.text.trim(),
                };

                try {
                  if (question == null) {
                    await _supabase.from('academic_questions').insert(questionData);
                    _showMessage('تمت إضافة السؤال بنجاح');
                  } else {
                    await _supabase.from('academic_questions').update(questionData).eq('id', question['id']);
                    _showMessage('تم تعديل السؤال بنجاح');
                  }
                  _loadAllData();
                } catch (e) {
                  _showMessage('خطأ في حفظ السؤال: $e', isError: true);
                  setState(() => _isLoading = false);
                }
              },
              child: const Text('حفظ', style: TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showBulkQuestionEditorDialog() {
    final contentController = TextEditingController();

    final String exampleText = '''
Q: ما هو التركيز الأساسي للبحث الصحي؟
A: علاج الأفراد
B: استنتاج مبادئ علمية للمستقبل
C: إدارة المستشفيات
D: لا شيء مما سبق
CORRECT: B
EXPLANATION: البحث يركز على المجموعات.
---
Q: السؤال الثاني هنا...
''';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: QalamColors.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'إضافة أسئلة بالكمية (للأسئلة العامة)',
          style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('يرجى لصق الأسئلة بالتنسيق التالي، واستخدام --- للفصل بين الأسئلة:',
                    style: TextStyle(color: Colors.red.shade900, fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade400)
                  ),
                  child: Text(exampleText, style: const TextStyle(fontSize: 12, fontFamily: 'monospace'), textDirection: TextDirection.ltr),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: contentController,
                  maxLines: 12,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                    labelText: 'الصق الأسئلة هنا...',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: QalamColors.teal, foregroundColor: QalamColors.cream),
            onPressed: () async {
              final text = contentController.text.trim();
              if (text.isEmpty) {
                _showMessage('الرجاء إدخال نص الأسئلة أولاً', isError: true);
                return;
              }

              Navigator.pop(context);
              setState(() => _isLoading = true);

              try {
                final parsedQuestions = _parseBulkQuestions(text, null);

                if (parsedQuestions.isEmpty) {
                  _showMessage('لم يتم التعرف على أي سؤال. تأكد من صحة التنسيق', isError: true);
                  setState(() => _isLoading = false);
                  return;
                }

                await _supabase.from('academic_questions').insert(parsedQuestions);
                _showMessage('تمت إضافة ${parsedQuestions.length} سؤال بنجاح!');
                _loadAllData();

              } catch (e) {
                _showMessage('خطأ أثناء الحفظ في قاعدة البيانات: $e', isError: true);
                setState(() => _isLoading = false);
              }
            },
            icon: const Icon(Icons.flash_on, size: 18),
            label: const Text('تحليل وحفظ', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // 💡 التعديل الأهم هنا لإصلاح مشكلة نوع البيانات
  List<Map<String, dynamic>> _parseBulkQuestions(String text, dynamic researchGuideId) {
    final questions = <Map<String, dynamic>>[];
    final blocks = text.split(RegExp(r'\n\s*---\s*\n|\n{3,}'));

    for (var block in blocks) {
      if (block.trim().isEmpty) continue;

      String q = '', a = '', b = '', c = '', d = '', correct = 'A', exp = '';

      for (var line in block.split('\n')) {
        line = line.trim();
        final upperLine = line.toUpperCase();

        if (upperLine.startsWith('Q:')) q = line.substring(2).trim();
        else if (upperLine.startsWith('A:')) a = line.substring(2).trim();
        else if (upperLine.startsWith('B:')) b = line.substring(2).trim();
        else if (upperLine.startsWith('C:')) c = line.substring(2).trim();
        else if (upperLine.startsWith('D:')) d = line.substring(2).trim();
        else if (upperLine.startsWith('CORRECT:')) correct = line.substring(8).trim().toUpperCase();
        else if (upperLine.startsWith('EXPLANATION:')) exp = line.substring(12).trim();
      }

      if (q.isNotEmpty && a.isNotEmpty && b.isNotEmpty) {
        // 💡 إجبار الماب على أن يكون من نوع dynamic ليقبل الأرقام والنصوص معاً
        final map = <String, dynamic>{
          'question_text': q,
          'option_a': a,
          'option_b': b,
          'option_c': c,
          'option_d': d,
          'explanation': exp,
        };

        if (researchGuideId != null) {
          map['research_guide_id'] = researchGuideId;
          map['correct_option'] = correct;
        } else {
          map['correct_answer'] = correct;
        }

        questions.add(map);
      }
    }
    return questions;
  }

  Future<void> _deleteQuestion(String id) async {
    setState(() => _isLoading = true);
    try {
      await _supabase.from('academic_questions').delete().eq('id', id);
      _showMessage('تم حذف السؤال بنجاح');
      _loadAllData();
    } catch (e) {
      _showMessage('خطأ أثناء الحذف: $e', isError: true);
      setState(() => _isLoading = false);
    }
  }


  Widget _buildStatsTab() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('نظرة عامة على النظام', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFE9E5D9))),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _buildStatCard('المشرفون', _totalAdmins.toString(), Icons.admin_panel_settings)),
              const SizedBox(width: 15),
              Expanded(child: _buildStatCard('الجامعات', _totalUniversities.toString(), Icons.account_balance)),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(child: _buildStatCard('المسابقات', _totalLiveSessions.toString(), Icons.quiz)),
              const SizedBox(width: 15),
              Expanded(child: _buildStatCard('التعليم العام', _totalGeneralTracks.toString(), Icons.school)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFFDCCDB7), borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          Icon(icon, size: 40, color: const Color(0xFF145A5C)),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF145A5C))),
          Text(title, style: const TextStyle(fontSize: 16, color: Color(0xFF145A5C))),
        ],
      ),
    );
  }

  Widget _buildAdminsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDCCDB7),
              foregroundColor: const Color(0xFF145A5C),
              minimumSize: const Size(double.infinity, 50),
            ),
            icon: const Icon(Icons.add),
            label: const Text('إضافة مشرف جديد', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            onPressed: () => _showAdminDialog(),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _adminsList.length,
            itemBuilder: (context, index) {
              final admin = _adminsList[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                color: const Color(0xFFE9E5D9),
                child: ListTile(
                  title: Text(admin['email'], style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF145A5C))),
                  subtitle: Text('الصلاحية: ${admin['role']}\nمجال الإشراف: ${_scopeLabel(admin['scope'])}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showAdminDialog(admin: admin)),
                      IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteAdmin(admin['id'].toString())),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAcademicTab() {
    return const AcademicStructureScreen(level: AcademicLevel.university, parentTitle: 'إدارة الهيكل الأكاديمي', embedded: true);
  }

  Widget _buildGeneralEducationTab() {
    return const GeneralEducationStructureScreen(level: GeneralEducationLevel.track, parentTitle: 'التعليم العام والقبول', embedded: true);
  }

  Widget _buildResearchGuideAdminTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDCCDB7),
              foregroundColor: const Color(0xFF145A5C),
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            icon: const Icon(Icons.post_add),
            label: const Text('كتابة ونشر محاضرة جديدة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            onPressed: () => _showResearchEditorDialog(),
          ),
        ),
        Expanded(
          child: _researchList.isEmpty
              ? const Center(child: Text('لا توجد محاضرات حالياً. ابدأ بإضافة المحاضرة الأولى!', style: TextStyle(color: QalamColors.cream)))
              : ListView.builder(
            itemCount: _researchList.length,
            itemBuilder: (context, index) {
              final article = _researchList[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                color: QalamColors.cream,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: QalamColors.teal.withValues(alpha: 0.2),
                    child: Text('${index + 1}', style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(article['title'], style: const TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal)),
                  subtitle: Text(
                    article['content'].toString().length > 50
                        ? '${article['content'].toString().substring(0, 50)}...'
                        : article['content'],
                    maxLines: 2,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showResearchEditorDialog(article: article)),
                      IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteArticle(article['id'].toString())),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionsAdminTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDCCDB7),
                    foregroundColor: const Color(0xFF145A5C),
                    minimumSize: const Size(0, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  icon: const Icon(Icons.add_task),
                  label: const Text('سؤال فردي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  onPressed: () => _showQuestionEditorDialog(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDCCDB7),
                    foregroundColor: const Color(0xFF145A5C),
                    minimumSize: const Size(0, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  icon: const Icon(Icons.library_add),
                  label: const Text('إضافة بالكمية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  onPressed: () => _showBulkQuestionEditorDialog(),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _questionsList.isEmpty
              ? const Center(child: Text('لا توجد أسئلة حالياً.', style: TextStyle(color: QalamColors.cream)))
              : ListView.builder(
            itemCount: _questionsList.length,
            itemBuilder: (context, index) {
              final q = _questionsList[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                color: QalamColors.cream,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  title: Text(q['question_text'] ?? 'بدون نص', style: const TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal)),
                  subtitle: Text('الإجابة الصحيحة: ${q['correct_answer']}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showQuestionEditorDialog(question: q)),
                      IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteQuestion(q['id'].toString())),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF145A5C),
      appBar: AppBar(
        title: const Text('لوحة تحكم المدير العام', style: TextStyle(color: Color(0xFFE9E5D9), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCCDB7)))
          : IndexedStack(
        index: _currentIndex,
        children: [
          _buildStatsTab(),
          _buildAdminsTab(),
          _buildAcademicTab(),
          _buildGeneralEducationTab(),
          _buildResearchGuideAdminTab(),
          _buildQuestionsAdminTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFFE9E5D9),
        selectedItemColor: const Color(0xFF145A5C),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        unselectedLabelStyle: const TextStyle(fontSize: 9),
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'الإحصائيات'),
          BottomNavigationBarItem(icon: Icon(Icons.manage_accounts), label: 'المشرفين'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance), label: 'الأكاديمي'),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'القبول'),
          BottomNavigationBarItem(icon: Icon(Icons.article), label: 'المقالات'),
          BottomNavigationBarItem(icon: Icon(Icons.help_outline), label: 'الأسئلة'),
        ],
      ),
    );
  }
}