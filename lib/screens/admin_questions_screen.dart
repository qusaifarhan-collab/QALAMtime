import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/database_service.dart';
import '../models/lecture_model.dart';
import '../models/question_model.dart';

class AdminQuestionsScreen extends StatefulWidget {
  final Lecture lecture;

  const AdminQuestionsScreen({Key? key, required this.lecture}) : super(key: key);

  @override
  State<AdminQuestionsScreen> createState() => _AdminQuestionsScreenState();
}

class _AdminQuestionsScreenState extends State<AdminQuestionsScreen> {
  final DatabaseService _dbService = DatabaseService();
  final _supabase = Supabase.instance.client; // 💡 تمت الإضافة للتعديل والحذف المباشر
  List<Question> _questions = [];
  bool _isLoading = true;
  bool _isSuperAdmin = false; // 💡 متغير الصلاحية

  @override
  void initState() {
    super.initState();
    _checkRole();
    _loadQuestions();
  }

  // 💡 دالة التحقق من الصلاحية
  Future<void> _checkRole() async {
    final email = _supabase.auth.currentUser?.email;
    if (email != null) {
      try {
        final res = await _supabase.from('authorized_roles').select('role').eq('email', email).maybeSingle();
        if (res != null && res['role'] == 'super_admin') {
          if (mounted) setState(() => _isSuperAdmin = true);
        }
      } catch (e) {}
    } else {
      // للمعاينة، جعلناها true. يرجى إعادتها إلى false عند الربط النهائي
      if (mounted) setState(() => _isSuperAdmin = true);
    }
  }

  Future<void> _loadQuestions() async {
    setState(() => _isLoading = true);
    try {
      final data = await _dbService.getQuestions(widget.lecture.id!);
      setState(() => _questions = data);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // =========================================================================
  // 1. الخيار الأول: الإدخال الفردي (Single Question Dialog) - (بدون تعديل)
  // =========================================================================
  void _showSingleAddDialog() {
    final qController = TextEditingController();
    final optAController = TextEditingController();
    final optBController = TextEditingController();
    final optCController = TextEditingController();
    final optDController = TextEditingController();
    String selectedCorrect = 'A';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFFE9E5D9),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('➕ إضافة سؤال فردي', style: TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: qController, maxLines: 2, decoration: const InputDecoration(labelText: 'نص السؤال الطبي...', border: OutlineInputBorder())),
                    const SizedBox(height: 10),
                    TextField(controller: optAController, decoration: const InputDecoration(labelText: 'الخيار (A)', border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(controller: optBController, decoration: const InputDecoration(labelText: 'الخيار (B)', border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(controller: optCController, decoration: const InputDecoration(labelText: 'الخيار (C)', border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(controller: optDController, decoration: const InputDecoration(labelText: 'الخيار (D)', border: OutlineInputBorder())),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedCorrect,
                      decoration: const InputDecoration(labelText: 'حدد الإجابة الصحيحة', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 'A', child: Text('الخيار (A)')),
                        DropdownMenuItem(value: 'B', child: Text('الخيار (B)')),
                        DropdownMenuItem(value: 'C', child: Text('الخيار (C)')),
                        DropdownMenuItem(value: 'D', child: Text('الخيار (D)')),
                      ],
                      onChanged: (val) => setDialogState(() => selectedCorrect = val!),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.red))),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF145A5C)),
                  onPressed: () async {
                    if (qController.text.trim().isNotEmpty && optAController.text.trim().isNotEmpty && optBController.text.trim().isNotEmpty) {
                      String correctText = optAController.text.trim();
                      if (selectedCorrect == 'B') correctText = optBController.text.trim();
                      if (selectedCorrect == 'C') correctText = optCController.text.trim();
                      if (selectedCorrect == 'D') correctText = optDController.text.trim();

                      final newQ = Question(
                        lectureId: widget.lecture.id!,
                        questionText: qController.text.trim(),
                        optionA: optAController.text.trim(),
                        optionB: optBController.text.trim(),
                        optionC: optCController.text.trim().isNotEmpty ? optCController.text.trim() : '-',
                        optionD: optDController.text.trim().isNotEmpty ? optDController.text.trim() : '-',
                        correctOption: correctText,
                      );

                      await _dbService.addQuestion(newQ);
                      if (context.mounted) {
                        Navigator.pop(context);
                        _loadQuestions();
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ السؤال الفردي بنجاح!'), backgroundColor: Colors.green));
                      }
                    }
                  },
                  child: const Text('حفظ السؤال', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // =========================================================================
  // 💡 إضافة الخيار الجديد: تعديل سؤال موجود (متاح للجميع)
  // =========================================================================
  void _showEditQuestionDialog(Question q) {
    final qController = TextEditingController(text: q.questionText);
    final optAController = TextEditingController(text: q.optionA);
    final optBController = TextEditingController(text: q.optionB);
    final optCController = TextEditingController(text: q.optionC);
    final optDController = TextEditingController(text: q.optionD);

    String selectedCorrect = 'A';
    if (q.correctOption == q.optionB) selectedCorrect = 'B';
    if (q.correctOption == q.optionC) selectedCorrect = 'C';
    if (q.correctOption == q.optionD) selectedCorrect = 'D';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFFE9E5D9),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('✏️ تعديل السؤال', style: TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: qController, maxLines: 2, decoration: const InputDecoration(labelText: 'نص السؤال الطبي...', border: OutlineInputBorder())),
                    const SizedBox(height: 10),
                    TextField(controller: optAController, decoration: const InputDecoration(labelText: 'الخيار (A)', border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(controller: optBController, decoration: const InputDecoration(labelText: 'الخيار (B)', border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(controller: optCController, decoration: const InputDecoration(labelText: 'الخيار (C)', border: OutlineInputBorder())),
                    const SizedBox(height: 8),
                    TextField(controller: optDController, decoration: const InputDecoration(labelText: 'الخيار (D)', border: OutlineInputBorder())),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedCorrect,
                      decoration: const InputDecoration(labelText: 'حدد الإجابة الصحيحة', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 'A', child: Text('الخيار (A)')),
                        DropdownMenuItem(value: 'B', child: Text('الخيار (B)')),
                        DropdownMenuItem(value: 'C', child: Text('الخيار (C)')),
                        DropdownMenuItem(value: 'D', child: Text('الخيار (D)')),
                      ],
                      onChanged: (val) => setDialogState(() => selectedCorrect = val!),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.red))),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF145A5C)),
                  onPressed: () async {
                    if (qController.text.trim().isNotEmpty) {
                      String correctText = optAController.text.trim();
                      if (selectedCorrect == 'B') correctText = optBController.text.trim();
                      if (selectedCorrect == 'C') correctText = optCController.text.trim();
                      if (selectedCorrect == 'D') correctText = optDController.text.trim();

                      Navigator.pop(context);
                      setState(() => _isLoading = true);

                      try {
                        await _supabase.from('questions').update({
                          'question_text': qController.text.trim(),
                          'option_a': optAController.text.trim(),
                          'option_b': optBController.text.trim(),
                          'option_c': optCController.text.trim().isNotEmpty ? optCController.text.trim() : '-',
                          'option_d': optDController.text.trim().isNotEmpty ? optDController.text.trim() : '-',
                          'correct_option': correctText,
                        }).eq('id', q.id!);

                        _loadQuestions();
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تعديل السؤال بنجاح!'), backgroundColor: Colors.green));
                      } catch (e) {
                        setState(() => _isLoading = false);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ أثناء التعديل: $e'), backgroundColor: Colors.red));
                      }
                    }
                  },
                  child: const Text('تحديث السؤال', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // 💡 إضافة دالة للحذف (للمشرف العام فقط)
  void _deleteQuestion(Question q) async {
    setState(() => _isLoading = true);
    try {
      await _supabase.from('questions').delete().eq('id', q.id!);
      _loadQuestions();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم الحذف بنجاح'), backgroundColor: Colors.red));
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ في الحذف: $e'), backgroundColor: Colors.red));
    }
  }


  // =========================================================================
  // 2. الخيار الثاني: الإدخال بالكمية مع المحلل الذكي الصامد (تم الحفاظ عليه كما هو)
  // =========================================================================
  List<Question> _parseBulkText(String text) {
    List<Question> parsedQuestions = [];
    String cleanText = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n').trim();
    List<String> lines = cleanText.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

    String currentQ = '';
    String currentA = '';
    String currentB = '';
    String currentC = '';
    String currentD = '';
    String currentAns = '';

    void saveCurrent() {
      if (currentQ.isNotEmpty && currentA.isNotEmpty && currentB.isNotEmpty) {
        String correctText = currentA;
        String ansUpper = currentAns.toUpperCase();

        if (ansUpper.startsWith('B') || ansUpper.contains('B.') || ansUpper.contains('B)') || ansUpper.contains(' 2') || ansUpper.contains('ب')) {
          correctText = currentB;
        } else if (ansUpper.startsWith('C') || ansUpper.contains('C.') || ansUpper.contains('C)') || ansUpper.contains(' 3') || ansUpper.contains('ج')) {
          correctText = currentC;
        } else if (ansUpper.startsWith('D') || ansUpper.contains('D.') || ansUpper.contains('D)') || ansUpper.contains(' 4') || ansUpper.contains('د')) {
          correctText = currentD;
        } else {
          String cleanAns = currentAns.replaceAll(RegExp(r'^(?:answer|ans|الإجابة|الاجابة|الجواب)\s*[:\-]?\s*(?:[a-d1-4أ-د][\.\:\-\)\s]+)?', caseSensitive: false), '').trim().toLowerCase();
          if (cleanAns.isNotEmpty) {
            if (currentB.toLowerCase().contains(cleanAns)) correctText = currentB;
            else if (currentC.toLowerCase().contains(cleanAns)) correctText = currentC;
            else if (currentD.toLowerCase().contains(cleanAns)) correctText = currentD;
            else correctText = currentA;
          } else {
            correctText = currentA;
          }
        }

        parsedQuestions.add(Question(
          lectureId: widget.lecture.id!,
          questionText: currentQ,
          optionA: currentA,
          optionB: currentB,
          optionC: currentC.isNotEmpty ? currentC : '-',
          optionD: currentD.isNotEmpty ? currentD : '-',
          correctOption: correctText,
        ));
      }
      currentQ = '';
      currentA = '';
      currentB = '';
      currentC = '';
      currentD = '';
      currentAns = '';
    }

    for (int i = 0; i < lines.length; i++) {
      String line = lines[i];

      if (line == '---' || line.startsWith('===')) {
        if (currentQ.isNotEmpty && currentA.isNotEmpty) {
          saveCurrent();
        }
        continue;
      }

      if (RegExp(r'^(?:answer|ans|الإجابة|الاجابة|الجواب)\s*[:\-]', caseSensitive: false).hasMatch(line) ||
          line.toLowerCase().startsWith('answer:') || line.toLowerCase().startsWith('ans:')) {
        currentAns = line.split(RegExp(r'[:\-]')).sublist(1).join(':').trim();
        saveCurrent();
        continue;
      }

      final matchA = RegExp(r'^(?:a|1|أ)[\.\:\-\)\s]\s*(.*)$', caseSensitive: false).firstMatch(line);
      final matchB = RegExp(r'^(?:b|2|ب)[\.\:\-\)\s]\s*(.*)$', caseSensitive: false).firstMatch(line);
      final matchC = RegExp(r'^(?:c|3|ج)[\.\:\-\)\s]\s*(.*)$', caseSensitive: false).firstMatch(line);
      final matchD = RegExp(r'^(?:d|4|د)[\.\:\-\)\s]\s*(.*)$', caseSensitive: false).firstMatch(line);

      if (matchA != null && currentQ.isNotEmpty && currentA.isEmpty) {
        currentA = matchA.group(1)?.trim() ?? '';
      } else if (matchB != null && currentA.isNotEmpty && currentB.isEmpty) {
        currentB = matchB.group(1)?.trim() ?? '';
      } else if (matchC != null && currentB.isNotEmpty && currentC.isEmpty) {
        currentC = matchC.group(1)?.trim() ?? '';
      } else if (matchD != null && currentC.isNotEmpty && currentD.isEmpty) {
        currentD = matchD.group(1)?.trim() ?? '';
      } else {
        if (currentA.isEmpty) {
          String cleanLine = line.replaceFirst(RegExp(r'^\d+[\.\:\-\)\s]+'), '').trim();
          currentQ = currentQ.isEmpty ? cleanLine : '$currentQ $cleanLine';
        } else {
          saveCurrent();
          currentQ = line.replaceFirst(RegExp(r'^\d+[\.\:\-\)\s]+'), '').trim();
        }
      }
    }
    saveCurrent();
    return parsedQuestions;
  }

  void _showBulkAddDialog() {
    final bulkController = TextEditingController();
    bool isUploading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFFE9E5D9),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('📦 إدخال الأسئلة بالكمية (Bulk Insert)', style: TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold)),
              content: SizedBox(
                width: 500,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('الصق الأسئلة مباشرة بأي صيغة كانت:', style: TextStyle(color: Color(0xFF145A5C), fontSize: 13, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    TextField(
                      controller: bulkController,
                      maxLines: 12,
                      style: const TextStyle(color: Color(0xFF145A5C), fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'مثال:\n1. Ramsay hunt syndrome all are true except:\na. VII Nerve is involved\nb. Facial muscle are involved\nc. Facial vesicle is seen\nd. Herpes zoster is etiologic agent\nAnswer: c\n---\n2. Next question...',
                        hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isUploading ? null : () => Navigator.pop(context),
                  child: const Text('إلغاء', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF145A5C)),
                  onPressed: isUploading ? null : () async {
                    final rawText = bulkController.text.trim();
                    if (rawText.isEmpty) return;

                    final questionsList = _parseBulkText(rawText);

                    if (questionsList.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('لم يتم التعرف على الأسئلة! تأكد من وجود نص السؤال والخيارات'), backgroundColor: Colors.orange),
                      );
                      return;
                    }

                    setDialogState(() => isUploading = true);

                    try {
                      for (var q in questionsList) {
                        await _dbService.addQuestion(q);
                      }
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('تمت إضافة وحفظ ${questionsList.length} أسئلة بنجاح! 🎉'), backgroundColor: Colors.green),
                        );
                        _loadQuestions();
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ أثناء الحفظ: $e'), backgroundColor: Colors.red));
                      }
                    }
                    setDialogState(() => isUploading = false);
                  },
                  child: isUploading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('حفظ الأسئلة بالكمية', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // =========================================================================
  // 3. بناء واجهة العرض
  // =========================================================================
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl, // 💡 توحيد الاتجاه
      child: Scaffold(
        backgroundColor: const Color(0xFF145A5C),
        appBar: AppBar(
          title: Text('أسئلة: ${widget.lecture.title}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: const Color(0xFFE9E5D9),
          centerTitle: true,
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,

        // 💡 إخفاء أزرار الإضافة إذا لم يكن المشرف العام
        floatingActionButton: _isSuperAdmin
            ? Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FloatingActionButton.extended(
              heroTag: 'bulk_add_btn',
              onPressed: _showBulkAddDialog,
              label: const Text('إدخال بالكمية (Bulk)', style: TextStyle(fontWeight: FontWeight.bold)),
              icon: const Icon(Icons.playlist_add),
              backgroundColor: const Color(0xFFDCCDB7),
              foregroundColor: const Color(0xFF145A5C),
            ),
            const SizedBox(height: 12),
            FloatingActionButton.extended(
              heroTag: 'single_add_btn',
              onPressed: _showSingleAddDialog,
              label: const Text('إضافة سؤال فردي', style: TextStyle(fontWeight: FontWeight.bold)),
              icon: const Icon(Icons.add_task),
              backgroundColor: const Color(0xFFE9E5D9),
              foregroundColor: const Color(0xFF145A5C),
            ),
          ],
        )
            : null,

        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCCDB7)))
            : _questions.isEmpty
            ? const Center(child: Text('لا توجد أسئلة في هذه المحاضرة.', style: TextStyle(fontSize: 18, color: Color(0xFFE9E5D9))))
            : ListView.builder(
          itemCount: _questions.length,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          itemBuilder: (context, index) {
            final q = _questions[index];
            return Card(
              color: const Color(0xFFE9E5D9),
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 💡 ترتيب السؤال مع أزرار التعديل والحذف
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text('${index + 1}. ${q.questionText}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF145A5C))),
                        ),
                        // 💡 زر التعديل (متاح للكل) وزر الحذف (للمشرف العام فقط)
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                              onPressed: () => _showEditQuestionDialog(q),
                            ),
                            if (_isSuperAdmin)
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                onPressed: () => _deleteQuestion(q),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const Divider(color: Color(0xFFDCCDB7), thickness: 1, height: 10),
                    _buildOptionRow('A', q.optionA, q.correctOption),
                    _buildOptionRow('B', q.optionB, q.correctOption),
                    _buildOptionRow('C', q.optionC, q.correctOption),
                    _buildOptionRow('D', q.optionD, q.correctOption),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOptionRow(String letter, String optionText, String correctText) {
    bool isCorrect = optionText == correctText;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text('$letter) ', style: TextStyle(fontWeight: FontWeight.bold, color: isCorrect ? Colors.green.shade700 : const Color(0xFF145A5C))),
          Expanded(
            child: Text(
              optionText,
              style: TextStyle(
                color: isCorrect ? Colors.green.shade700 : const Color(0xFF145A5C).withOpacity(0.8),
                fontWeight: isCorrect ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          if (isCorrect) Icon(Icons.check_circle, color: Colors.green.shade700, size: 18),
        ],
      ),
    );
  }
}