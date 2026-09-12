import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme/qalam_colors.dart';

// 💡 1. إضافة مستوى الوحدة (unit)
enum GeneralEducationLevel { track, subject, unit, questions }

class GeneralEducationStructureScreen extends StatefulWidget {
  final GeneralEducationLevel level;
  final String? parentId;
  final String parentTitle;
  final bool embedded;

  const GeneralEducationStructureScreen({
    super.key,
    this.level = GeneralEducationLevel.track,
    this.parentId,
    this.parentTitle = 'التعليم العام والقبول',
    this.embedded = false,
  });

  @override
  State<GeneralEducationStructureScreen> createState() =>
      _GeneralEducationStructureScreenState();
}

class _GeneralEducationStructureScreenState
    extends State<GeneralEducationStructureScreen> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _items = [];
  bool _isLoading = true;

  // 💡 2. تحديث الجداول
  String get _tableName {
    switch (widget.level) {
      case GeneralEducationLevel.track:
        return 'general_tracks';
      case GeneralEducationLevel.subject:
        return 'general_subjects';
      case GeneralEducationLevel.unit:
        return 'general_units';
      case GeneralEducationLevel.questions:
        return 'general_questions';
    }
  }

  // 💡 3. تحديث مفاتيح الربط الأجنبية
  String get _parentForeignKey {
    switch (widget.level) {
      case GeneralEducationLevel.track:
        return '';
      case GeneralEducationLevel.subject:
        return 'track_id';
      case GeneralEducationLevel.unit:
        return 'subject_id';
      case GeneralEducationLevel.questions:
        return 'unit_id'; // الأسئلة أصبحت ترتبط بالوحدة
    }
  }

  String get _levelLabel {
    switch (widget.level) {
      case GeneralEducationLevel.track:
        return 'مسار';
      case GeneralEducationLevel.subject:
        return 'مادة';
      case GeneralEducationLevel.unit:
        return 'وحدة دراسية';
      case GeneralEducationLevel.questions:
        return 'سؤال';
    }
  }

  // 💡 4. تحديث التسلسل الهرمي
  GeneralEducationLevel? get _nextLevel {
    switch (widget.level) {
      case GeneralEducationLevel.track:
        return GeneralEducationLevel.subject;
      case GeneralEducationLevel.subject:
        return GeneralEducationLevel.unit;
      case GeneralEducationLevel.unit:
        return GeneralEducationLevel.questions;
      case GeneralEducationLevel.questions:
        return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchItems();
  }

  Future<void> _fetchItems() async {
    setState(() => _isLoading = true);
    try {
      dynamic query = _supabase.from(_tableName).select();
      if (_parentForeignKey.isNotEmpty && widget.parentId != null) {
        query = query.eq(_parentForeignKey, widget.parentId!);
      }
      final response = await query.order('created_at', ascending: false);
      if (mounted) {
        setState(() {
          _items = List<Map<String, dynamic>>.from(response);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showSnackBar('خطأ أثناء جلب البيانات: $e', isError: true);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  void _showNameDialog({Map<String, dynamic>? item}) {
    final controller = TextEditingController(text: item?['name'] ?? '');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: QalamColors.cream,
        title: Text(
          item == null
              ? 'إضافة $_levelLabel جديد'
              : 'تعديل $_levelLabel',
          style: const TextStyle(
            color: QalamColors.teal,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: 'اسم الـ $_levelLabel',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: QalamColors.teal),
            onPressed: () async {
              final text = controller.text.trim();
              if (text.isEmpty) return;
              Navigator.pop(context);
              setState(() => _isLoading = true);
              try {
                if (item == null) {
                  final data = <String, dynamic>{'name': text};
                  if (_parentForeignKey.isNotEmpty && widget.parentId != null) {
                    data[_parentForeignKey] = widget.parentId!;
                  }
                  await _supabase.from(_tableName).insert(data);
                  _showSnackBar('تمت الإضافة بنجاح');
                } else {
                  await _supabase
                      .from(_tableName)
                      .update({'name': text})
                      .eq('id', item['id']);
                  _showSnackBar('تم التعديل بنجاح');
                }
                _fetchItems();
              } catch (e) {
                setState(() => _isLoading = false);
                _showSnackBar('خطأ أثناء الحفظ: $e', isError: true);
              }
            },
            child: const Text('حفظ', style: TextStyle(color: QalamColors.cream)),
          ),
        ],
      ),
    );
  }

  void _showAddQuestionOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: QalamColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'إضافة أسئلة',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: QalamColors.teal,
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.add_circle_outline, color: QalamColors.teal),
                title: const Text('إضافة مفردة', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('إضافة سؤال واحد عبر نموذج'),
                onTap: () {
                  Navigator.pop(context);
                  _showQuestionDialog();
                },
              ),
              ListTile(
                leading: const Icon(Icons.library_add, color: QalamColors.teal),
                title: const Text('إضافة بالكمية', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('لصق مجموعة أسئلة نصية دفعة واحدة'),
                onTap: () {
                  Navigator.pop(context);
                  _showBulkImportDialog();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBulkImportDialog() {
    final rawController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: QalamColors.cream,
        title: const Text(
          'إضافة بالكمية',
          style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'الصق الأسئلة هنا. افصل بين كل سؤال بـ ---',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                const Text(
                  'خيارات متعددة:\nالسؤال\nA: ...\nB: ...\nC: ...\nD: ...\nANSWER: A\n\nصح وخطأ:\nالسؤال\nTYPE: true_false\nANSWER: صح',
                  style: TextStyle(fontSize: 11, color: QalamColors.teal),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: rawController,
                  maxLines: 12,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'الصق الأسئلة هنا...',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: QalamColors.teal),
            onPressed: () async {
              final raw = rawController.text.trim();
              if (raw.isEmpty) return;
              Navigator.pop(context);
              await _submitBulkQuestions(raw);
            },
            child: const Text('رفع الأسئلة', style: TextStyle(color: QalamColors.cream)),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _parseGeneralQuestions(String rawText, String unitId) {
    final questions = <Map<String, dynamic>>[];
    final blocks = rawText.split(RegExp(r'---+'));

    for (final block in blocks) {
      final lines = block
          .trim()
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();
      if (lines.isEmpty) continue;

      String questionText = '';
      String? explicitType;
      String optA = '';
      String optB = '';
      String optC = '';
      String optD = '';
      String answerRaw = '';

      for (int i = 0; i < lines.length; i++) {
        final line = lines[i];
        final lower = line.toLowerCase();

        if (RegExp(r'^(type|نوع)', caseSensitive: false).hasMatch(line)) {
          final typeVal = line.split(':').last.trim().toLowerCase();
          if (typeVal.contains('true') ||
              typeVal.contains('false') ||
              typeVal.contains('صح') ||
              typeVal.contains('tf')) {
            explicitType = 'true_false';
          } else {
            explicitType = 'mcq';
          }
          continue;
        }

        if (_matchOption(line, 'A')) {
          optA = _extractOptionValue(line);
          continue;
        }
        if (_matchOption(line, 'B')) {
          optB = _extractOptionValue(line);
          continue;
        }
        if (_matchOption(line, 'C')) {
          optC = _extractOptionValue(line);
          continue;
        }
        if (_matchOption(line, 'D')) {
          optD = _extractOptionValue(line);
          continue;
        }

        if (RegExp(r'^(answer|الاجابة|الإجابة)', caseSensitive: false).hasMatch(lower)) {
          answerRaw = line.split(':').last.trim();
          continue;
        }

        if (questionText.isEmpty) {
          questionText = line.replaceFirst(RegExp(r'^\d+[\.\-\)]\s*'), '');
        }
      }

      if (questionText.isEmpty) continue;

      final isTrueFalse = explicitType == 'true_false' ||
          _isTrueFalseQuestion(optA, optB, optC, optD, answerRaw);

      if (isTrueFalse) {
        final correct = _normalizeTrueFalseAnswer(answerRaw, optA, optB);
        questions.add({
          'unit_id': unitId, // 💡 ربط السؤال بالوحدة
          'question_text': questionText,
          'question_type': 'true_false',
          'option_a': 'صح',
          'option_b': 'خطأ',
          'option_c': null,
          'option_d': null,
          'correct_answer': correct,
        });
      } else if (optA.isNotEmpty && optB.isNotEmpty) {
        questions.add({
          'unit_id': unitId, // 💡 ربط السؤال بالوحدة
          'question_text': questionText,
          'question_type': 'mcq',
          'option_a': optA,
          'option_b': optB,
          'option_c': optC.isNotEmpty ? optC : null,
          'option_d': optD.isNotEmpty ? optD : null,
          'correct_answer': _normalizeMcqAnswer(answerRaw),
        });
      }
    }
    return questions;
  }

  bool _matchOption(String line, String letter) {
    final arabic = {'A': 'أ', 'B': 'ب', 'C': 'ج', 'D': 'د'}[letter]!;
    return RegExp('^$letter[:\\-\\.]\\s*', caseSensitive: false).hasMatch(line) ||
        line.startsWith('$arabic:') ||
        line.startsWith('$arabic -') ||
        line.startsWith('$arabic.');
  }

  String _extractOptionValue(String line) {
    final match = RegExp(r'^[^:\-\.]+[:\-\.]\s*(.*)').firstMatch(line);
    return match?.group(1)?.trim() ?? line.substring(2).trim();
  }

  bool _isTrueFalseQuestion(
      String optA,
      String optB,
      String optC,
      String optD,
      String answerRaw,
      ) {
    if (optC.isNotEmpty || optD.isNotEmpty) return false;
    final tfPattern = RegExp(r'^(صح|خطأ|true|false|ص|خ)$', caseSensitive: false);
    if (tfPattern.hasMatch(answerRaw)) return true;
    if (optA.isNotEmpty &&
        optB.isNotEmpty &&
        _isTfOption(optA) &&
        _isTfOption(optB)) {
      return true;
    }
    return optA.isEmpty && optB.isEmpty && tfPattern.hasMatch(answerRaw);
  }

  bool _isTfOption(String text) {
    return RegExp(r'^(صح|خطأ|true|false)$', caseSensitive: false).hasMatch(text.trim());
  }

  String _normalizeTrueFalseAnswer(String answerRaw, String optA, String optB) {
    final a = answerRaw.trim().toLowerCase();
    const trueValues = ['true', 'صح', 'ص', 'a', 'أ'];
    const falseValues = ['false', 'خطأ', 'خ', 'b', 'ب'];
    if (trueValues.contains(a)) return 'true';
    if (falseValues.contains(a)) return 'false';
    if (answerRaw == optA) return 'true';
    if (answerRaw == optB) return 'false';
    return 'true';
  }

  String _normalizeMcqAnswer(String answerRaw) {
    final a = answerRaw.toUpperCase().trim();
    if (a.contains('A') || a.contains('أ')) return 'A';
    if (a.contains('B') || a.contains('ب')) return 'B';
    if (a.contains('C') || a.contains('ج')) return 'C';
    if (a.contains('D') || a.contains('د')) return 'D';
    return 'A';
  }

  Future<void> _submitBulkQuestions(String rawText) async {
    if (widget.parentId == null) return;

    final parsed = _parseGeneralQuestions(rawText, widget.parentId!);
    if (parsed.isEmpty) {
      _showSnackBar('تعذر تحليل الأسئلة. تأكد من التنسيق والفصل بـ ---', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _supabase.from('general_questions').insert(parsed);
      _showSnackBar('تمت إضافة ${parsed.length} سؤال بنجاح');
      _fetchItems();
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('خطأ أثناء الرفع: $e', isError: true);
    }
  }

  void _showQuestionDialog({Map<String, dynamic>? question}) {
    final textController =
    TextEditingController(text: question?['question_text'] ?? '');
    final optA = TextEditingController(text: question?['option_a'] ?? '');
    final optB = TextEditingController(text: question?['option_b'] ?? '');
    final optC = TextEditingController(text: question?['option_c'] ?? '');
    final optD = TextEditingController(text: question?['option_d'] ?? '');

    String questionType = question?['question_type'] ?? 'mcq';
    String correctAnswer = question?['correct_answer'] ?? 'A';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: QalamColors.cream,
          title: Text(
            question == null ? 'إضافة سؤال جديد' : 'تعديل السؤال',
            style: const TextStyle(
              color: QalamColors.teal,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  value: questionType,
                  decoration: const InputDecoration(labelText: 'نوع السؤال'),
                  items: const [
                    DropdownMenuItem(
                      value: 'mcq',
                      child: Text('خيارات متعددة'),
                    ),
                    DropdownMenuItem(
                      value: 'true_false',
                      child: Text('صح وخطأ'),
                    ),
                  ],
                  onChanged: (val) {
                    setDialogState(() {
                      questionType = val!;
                      correctAnswer =
                      questionType == 'true_false' ? 'true' : 'A';
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: textController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'نص السؤال',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                if (questionType == 'true_false') ...[
                  const Text(
                    'الإجابة الصحيحة:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: QalamColors.teal,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('صح'),
                          value: 'true',
                          groupValue: correctAnswer,
                          activeColor: QalamColors.teal,
                          onChanged: (v) =>
                              setDialogState(() => correctAnswer = v!),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('خطأ'),
                          value: 'false',
                          groupValue: correctAnswer,
                          activeColor: QalamColors.teal,
                          onChanged: (v) =>
                              setDialogState(() => correctAnswer = v!),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  const Text(
                    'الخيارات (حدد الإجابة الصحيحة):',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: QalamColors.teal,
                    ),
                  ),
                  _mcqOptionField('أ', 'A', optA, correctAnswer, (v) {
                    setDialogState(() => correctAnswer = v);
                  }),
                  _mcqOptionField('ب', 'B', optB, correctAnswer, (v) {
                    setDialogState(() => correctAnswer = v);
                  }),
                  _mcqOptionField('ج', 'C', optC, correctAnswer, (v) {
                    setDialogState(() => correctAnswer = v);
                  }),
                  _mcqOptionField('د', 'D', optD, correctAnswer, (v) {
                    setDialogState(() => correctAnswer = v);
                  }),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: QalamColors.teal),
              onPressed: () async {
                final qText = textController.text.trim();
                if (qText.isEmpty) return;
                if (questionType == 'mcq') {
                  if (optA.text.trim().isEmpty ||
                      optB.text.trim().isEmpty ||
                      optC.text.trim().isEmpty ||
                      optD.text.trim().isEmpty) {
                    _showSnackBar('يرجى ملء جميع الخيارات', isError: true);
                    return;
                  }
                }
                Navigator.pop(context);
                setState(() => _isLoading = true);
                try {
                  final data = <String, dynamic>{
                    'question_text': qText,
                    'question_type': questionType,
                    'correct_answer': correctAnswer,
                    'option_a':
                    questionType == 'mcq' ? optA.text.trim() : 'صح',
                    'option_b':
                    questionType == 'mcq' ? optB.text.trim() : 'خطأ',
                    'option_c': questionType == 'mcq' ? optC.text.trim() : null,
                    'option_d': questionType == 'mcq' ? optD.text.trim() : null,
                    'unit_id': widget.parentId, // 💡 ربط السؤال بالوحدة بدلاً من المادة
                  };
                  if (question == null) {
                    await _supabase.from('general_questions').insert(data);
                    _showSnackBar('تمت إضافة السؤال بنجاح');
                  } else {
                    data.remove('unit_id');
                    await _supabase
                        .from('general_questions')
                        .update(data)
                        .eq('id', question['id']);
                    _showSnackBar('تم تعديل السؤال بنجاح');
                  }
                  _fetchItems();
                } catch (e) {
                  setState(() => _isLoading = false);
                  _showSnackBar('خطأ أثناء الحفظ: $e', isError: true);
                }
              },
              child: const Text('حفظ', style: TextStyle(color: QalamColors.cream)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mcqOptionField(
      String label,
      String value,
      TextEditingController controller,
      String selected,
      ValueChanged<String> onSelect,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Radio<String>(
            value: value,
            groupValue: selected,
            activeColor: QalamColors.teal,
            onChanged: (v) => onSelect(v!),
          ),
          SizedBox(
            width: 24,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'الخيار $label',
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteItem(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: QalamColors.cream,
        title: const Text(
          'تأكيد الحذف',
          style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold),
        ),
        content: Text(
          widget.level == GeneralEducationLevel.questions
              ? 'هل أنت متأكد من حذف هذا السؤال؟'
              : 'هل أنت متأكد من الحذف؟ سيتم حذف جميع المحتويات التابعة تلقائياً.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _isLoading = true);
    try {
      await _supabase.from(_tableName).delete().eq('id', id);
      _showSnackBar('تم الحذف بنجاح');
      _fetchItems();
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('خطأ أثناء الحذف: $e', isError: true);
    }
  }

  String _questionTypeLabel(String? type) {
    switch (type) {
      case 'mcq':
        return 'خيارات متعددة';
      case 'true_false':
        return 'صح وخطأ';
      default:
        return type ?? '';
    }
  }

  String _correctAnswerLabel(Map<String, dynamic> q) {
    if (q['question_type'] == 'true_false') {
      return q['correct_answer'] == 'true' ? 'صح' : 'خطأ';
    }
    final map = {'A': 'أ', 'B': 'ب', 'C': 'ج', 'D': 'د'};
    return map[q['correct_answer']] ?? q['correct_answer'] ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final isQuestions = widget.level == GeneralEducationLevel.questions;

    final body = Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: QalamColors.sand,
              foregroundColor: QalamColors.teal,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.add),
            label: Text(
              isQuestions ? 'إضافة سؤال جديد' : 'إضافة $_levelLabel جديد',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            onPressed: () => isQuestions
                ? _showAddQuestionOptions()
                : _showNameDialog(),
          ),
        ),
        Expanded(
          child: _isLoading
              ? const Center(
            child: CircularProgressIndicator(color: QalamColors.sand),
          )
              : _items.isEmpty
              ? Center(
            child: Text(
              isQuestions
                  ? 'لا توجد أسئلة مضافة بعد'
                  : 'لا توجد عناصر مضافة بعد',
              style: const TextStyle(
                color: QalamColors.cream,
                fontSize: 16,
              ),
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = _items[index];
              final hasNext = _nextLevel != null;

              if (isQuestions) {
                return Card(
                  color: QalamColors.cream,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(
                      item['question_text'] ?? '',
                      style: const TextStyle(
                        color: QalamColors.teal,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '${_questionTypeLabel(item['question_type'])} — الإجابة: ${_correctAnswerLabel(item)}',
                      style: const TextStyle(fontSize: 13),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () =>
                              _showQuestionDialog(question: item),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteItem(item['id']),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Card(
                color: QalamColors.cream,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  title: Text(
                    item['name'] ?? '',
                    style: const TextStyle(
                      color: QalamColors.teal,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showNameDialog(item: item),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteItem(item['id']),
                      ),
                      if (hasNext)
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: QalamColors.teal,
                        ),
                    ],
                  ),
                  onTap: hasNext
                      ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            GeneralEducationStructureScreen(
                              level: _nextLevel!,
                              parentId: item['id'],
                              parentTitle: item['name'] ?? '',
                            ),
                      ),
                    );
                  }
                      : null,
                ),
              );
            },
          ),
        ),
      ],
    );

    if (widget.embedded) return body;

    return Scaffold(
      backgroundColor: QalamColors.teal,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          widget.parentTitle,
          style: const TextStyle(
            color: QalamColors.cream,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: QalamColors.cream),
      ),
      body: body,
    );
  }
}