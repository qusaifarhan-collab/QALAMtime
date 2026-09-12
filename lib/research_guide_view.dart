import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'qalam_ai_service.dart';
import 'theme/qalam_colors.dart';

class ResearchGuideView extends StatefulWidget {
  const ResearchGuideView({super.key});

  @override
  State<ResearchGuideView> createState() => _ResearchGuideViewState();
}

class _ResearchGuideViewState extends State<ResearchGuideView> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _steps = [];
  bool _isLoading = true;

  bool _isGlobalArabic = false;

  final Map<String, bool> _isTranslating = {};
  final List<GlobalKey> _stepKeys = [];

  @override
  void initState() {
    super.initState();
    _fetchResearchArticles();
  }

  Future<void> _fetchResearchArticles() async {
    setState(() => _isLoading = true);
    try {
      final res = await _supabase
          .from('research_guide')
          .select()
          .order('created_at', ascending: true);

      if (mounted) {
        setState(() {
          _steps = List<Map<String, dynamic>>.from(res).map((item) {
            return {...item, 'isCompleted': false};
          }).toList();

          _stepKeys.clear();
          for (var i = 0; i < _steps.length; i++) {
            _stepKeys.add(GlobalKey());
          }

          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في جلب المحاضرات: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _scrollToStep(int index) {
    final key = _stepKeys[index];
    if (key.currentContext != null) {
      Scrollable.ensureVisible(
        key.currentContext!,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
        alignment: 0.1,
      );
    }
  }

  Future<void> _translateAndSaveToSupabase(String id, String contentEn) async {
    setState(() => _isTranslating[id] = true);
    try {
      final prompt = '''
أنت أستاذ طب أكاديمي. قم بترجمة هذه المحاضرة من الإنجليزية إلى العربية بأسلوب علمي ومنسق جداً.
استخدم لغة سهلة الفهم للطلاب، ونظم المعلومات المهمة في نقاط أو جداول إذا أمكن.
النص الإنجليزي:
"$contentEn"
''';

      final String translatedText = await QalamAiService.generateText(prompt);

      await _supabase
          .from('research_guide')
          .update({'content_ar': translatedText})
          .eq('id', id);

      if (mounted) {
        final stepIndex = _steps.indexWhere((s) => s['id'].toString() == id);
        if (stepIndex != -1) {
          setState(() {
            _steps[stepIndex]['content_ar'] = translatedText;
            _isTranslating[id] = false;
          });
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تمت الترجمة والحفظ بنجاح!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isTranslating[id] = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _openQuizForStep(dynamic stepId, String stepTitle) async {
    final res = await _supabase
        .from('research_quiz_questions')
        .select()
        .eq('research_guide_id', stepId);

    final List<Map<String, dynamic>> quizQuestions = List<Map<String, dynamic>>.from(res);

    if (!mounted) return;

    if (quizQuestions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isGlobalArabic ? 'لا توجد أسئلة مضافة لهذه المحاضرة بعد.' : 'No quiz questions added yet.'),
          backgroundColor: QalamColors.teal,
        ),
      );
      return;
    }

    int currentQuestionIndex = 0;
    int score = 0;
    bool isAnswered = false;
    String? selectedOption;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            bool isFinished = currentQuestionIndex >= quizQuestions.length;
            final q = !isFinished ? quizQuestions[currentQuestionIndex] : null;

            return Directionality(
              textDirection: TextDirection.ltr,
              child: AlertDialog(
                backgroundColor: QalamColors.cream,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                title: Text(
                  isFinished ? 'Quiz Completed!' : 'Question ${currentQuestionIndex + 1} of ${quizQuestions.length}',
                  style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold),
                ),
                content: SizedBox(
                  width: double.maxFinite,
                  child: isFinished
                      ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.emoji_events, size: 70, color: Colors.amber),
                      const SizedBox(height: 12),
                      Text('Score: $score / ${quizQuestions.length}',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: QalamColors.teal)),
                    ],
                  )
                      : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(q!['question_text'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 16),
                        ...['A', 'B', 'C', 'D'].map((key) {
                          String optionText = q['option_${key.toLowerCase()}'];
                          bool isCorrect = q['correct_option'].toString().toUpperCase() == key;
                          bool isSelected = selectedOption == key;

                          Color bg = Colors.white;
                          Color border = Colors.grey.shade300;
                          if (isAnswered) {
                            if (isCorrect) {
                              bg = Colors.green.shade100;
                              border = Colors.green;
                            } else if (isSelected) {
                              bg = Colors.red.shade100;
                              border = Colors.red;
                            }
                          }

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: InkWell(
                              onTap: isAnswered ? null : () {
                                setStateDialog(() {
                                  selectedOption = key;
                                  isAnswered = true;
                                  if (isCorrect) score++;
                                });
                              },
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: bg,
                                  border: Border.all(color: border, width: 1.5),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text('$key) $optionText', style: const TextStyle(fontWeight: FontWeight.w600)),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                actions: [
                  if (!isFinished)
                    ElevatedButton(
                      onPressed: isAnswered
                          ? () {
                        setStateDialog(() {
                          currentQuestionIndex++;
                          isAnswered = false;
                          selectedOption = null;
                        });
                      }
                          : null,
                      style: ElevatedButton.styleFrom(backgroundColor: QalamColors.teal, foregroundColor: QalamColors.cream),
                      child: const Text('Next'),
                    ),
                  if (isFinished)
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(backgroundColor: QalamColors.teal, foregroundColor: QalamColors.cream),
                      child: const Text('Close'),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 💡 تصميم الأيقونة الخضراء الصغيرة فقط (بدون مستطيل) - تُعرض وسط النص
  Widget _buildSmallGreenImageIcon(String url) {
    if (url.trim().isEmpty) return const SizedBox.shrink();

    return InkWell(
      onTap: () {
        showDialog(
          context: context,
          builder: (ctx) => Dialog(
            backgroundColor: Colors.black87,
            insetPadding: const EdgeInsets.all(10),
            child: Stack(
              alignment: AlignmentDirectional.topEnd,
              children: [
                InteractiveViewer(
                  child: Center(
                    child: Image.network(
                      url,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.broken_image, color: Colors.grey, size: 50),
                          SizedBox(height: 10),
                          Text('الصورة غير متاحة أو تم حذفها', style: TextStyle(color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
          ),
        );
      },
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
        child: Icon(Icons.image, color: Colors.green, size: 24), // أيقونة خضراء صغيرة فقط
      ),
    );
  }

  Widget _buildTableOfContents() {
    const syllabusEn = '''
## Step 1: Introduction to Research & Types of Papers
*Why do researchers write medical papers, and what is the difference between writing from your desk or doing a study in the hospital?*  
- What is health research and why does it matter?  
- The pyramid of evidence: Which papers are strongest?  
- Original papers vs. Review papers

---
## Step 2: Finding Ideas & Writing the Research Question
*How do you take a simple medical thought and turn it into a clear, scientific question?*  
- How to choose a good clinical topic  
- The core formula: Exposure, Disease, Population [E-D-P]  
- What makes your research idea new and original?  

---
## Step 3: Searching Medical Databases
*How do you search online libraries like PubMed and Google Scholar to find what other researchers
 already discovered?*  
- Easy search tips for Google Scholar and PubMed  
- Using MeSH terms and simple words like AND, OR  
- How to know good medical journals

---
## Step 4: AI Research Tools & Managing References
*How can modern digital tools help you read, summarize, and organize references in seconds?*  
- Connecting related papers with apps like Connected Papers  
- Using academic software to analyze complex articles  
- How to save and organize references using the Vancouver style  

---
## Step 5: Planning Your Study & Writing the Proposal
*How do you write your research plan (Proposal) so the hospital and committee agree to support your project?*  
- Choosing the most important health problem to study  
- Writing the research plan in the future tense  
- Key parts of a proposal: Goals, methods, timeline, budget, and ethics  
''';

    const syllabusAr = '''
## الخطوة 1: مقدمة في البحث العلمي وأنواع الأوراق البحثية
*لماذا يكتب الأطباء الأبحاث، وما الفرق بين الكتابة المكتبية والدراسة الميدانية؟*
- ما هو البحث الصحي ولماذا هو مهم؟
- هرم الأدلة: أي الأوراق البحثية أقوى؟
- الأوراق الأصلية مقابل الأوراق المرجعية

---
## الخطوة 2: إيجاد الأفكار وكتابة السؤال البحثي
*كيف تحول فكرة طبية بسيطة إلى سؤال علمي واضح؟*
- كيفية اختيار موضوع سريري مناسب
- المعادلة الأساسية: التعرض، المرض، السكان [E-D-P]
- ما الذي يجعل فكرتك البحثية جديدة ومبتكرة؟

---
## الخطوة 3: البحث في قواعد البيانات الطبية
*كيف تبحث في المكتبات الرقمية مثل PubMed لتجد ما اكتشفه الآخرون؟*
- نصائح بحث سهلة في Google Scholar و PubMed
- استخدام مصطلحات MeSH وكلمات الربط AND, OR
- كيف تعرف المجلات الطبية الموثوقة

---
## الخطوة 4: أدوات الذكاء الاصطناعي وإدارة المراجع
*كيف تساعدك الأدوات الرقمية الحديثة في قراءة وتلخيص المراجع في ثوانٍ؟*
- ربط الأبحاث المشابهة باستخدام تطبيقات مثل Connected Papers
- استخدام البرامج الأكاديمية لتحليل المقالات المعقدة
- كيفية حفظ وتنظيم المراجع باستخدام أسلوب Vancouver

---
## الخطوة 5: التخطيط لدراستك وكتابة المقترح (Proposal)
*كيف تكتب خطة بحثك ليوافق المستشفى واللجنة على دعم مشروعك؟*
- اختيار المشكلة الصحية الأهم للدراسة
- كتابة خطة البحث بصيغة المستقبل
- الأجزاء الرئيسية للمقترح: الأهداف، الطرق، الجدول الزمني، والميزانية
''';

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: QalamColors.cream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.transparent, width: 1.5),
      ),
      child: ExpansionTile(
        initiallyExpanded: true,
        tilePadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        iconColor: QalamColors.teal,
        collapsedIconColor: QalamColors.teal,
        title: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: QalamColors.teal, borderRadius: BorderRadius.circular(10)),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 16,
                backgroundColor: QalamColors.sand,
                child: Icon(Icons.format_list_bulleted, color: QalamColors.teal, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _isGlobalArabic ? 'منهج البحث العلمي الطبي (الفهرس)' : 'Master Medical Research Curriculum (Syllabus)',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: QalamColors.cream),
                ),
              ),
            ],
          ),
        ),
        children: [
          Container(
            decoration: const BoxDecoration(
              border: BorderDirectional(start: BorderSide(color: QalamColors.teal, width: 2.5)),
            ),
            margin: const EdgeInsetsDirectional.only(start: 24),
            padding: const EdgeInsetsDirectional.only(start: 20, top: 10, bottom: 20, end: 16),
            child: Container(
              width: double.infinity,
              alignment: AlignmentDirectional.topStart,
              child: MarkdownBody(
                data: _isGlobalArabic ? syllabusAr : syllabusEn,
                selectable: true,
                styleSheet: MarkdownStyleSheet(
                  h2: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: QalamColors.teal),
                  em: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: Colors.brown.shade700, fontStyle: FontStyle.italic),
                  p: const TextStyle(fontSize: 14, height: 1.6, color: Colors.black87),
                  listBullet: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold),
                  horizontalRuleDecoration: BoxDecoration(border: Border(top: BorderSide(width: 1.5, color: Colors.grey.shade300))),
                  tableBorder: TableBorder.all(color: QalamColors.teal.withValues(alpha: 0.5), width: 1.5),
                  tableCellsPadding: const EdgeInsets.all(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        color: QalamColors.teal,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 20.0, right: 16.0, top: 20.0, bottom: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        _isGlobalArabic ? 'دليل البحث العلمي' : 'Medical Research Guide',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: QalamColors.cream),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: QalamColors.teal.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: QalamColors.sand),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('EN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                          Switch(
                            value: _isGlobalArabic,
                            activeColor: QalamColors.sand,
                            inactiveTrackColor: Colors.grey.shade400,
                            onChanged: (val) {
                              setState(() {
                                _isGlobalArabic = val;
                              });
                            },
                          ),
                          const Text('AR', style: TextStyle(color: QalamColors.sand, fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: QalamColors.sand))
                    : RefreshIndicator(
                  onRefresh: _fetchResearchArticles,
                  color: QalamColors.teal,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Column(
                        children: [
                          _buildTableOfContents(),

                          ...List.generate(_steps.length, (index) {
                            final step = _steps[index];
                            final id = step['id'].toString();
                            bool isCompleted = step['isCompleted'] ?? false;

                            String title = step['title'] ?? 'Untitled';
                            if (_isGlobalArabic && step.containsKey('title_ar') && step['title_ar'] != null && step['title_ar'].toString().trim().isNotEmpty) {
                              title = step['title_ar'];
                            }

                            final String contentEn = step['content'] ?? '';
                            final String contentAr = step.containsKey('content_ar') ? (step['content_ar'] ?? '') : '';

                            // 💡 المتغير imageUrl مستخرج من الداتا بيز ولكنه لن يرسم في الأسفل لأننا حذفنا الكود المسؤول عنه بالأسفل

                            bool hasArabicText = contentAr.trim().isNotEmpty;
                            bool showArabicLayout = _isGlobalArabic && hasArabicText;
                            bool needsTranslation = _isGlobalArabic && !hasArabicText;

                            String displayContent = contentEn;
                            if (showArabicLayout) {
                              displayContent = contentAr;
                            } else if (needsTranslation) {
                              displayContent = "⚠️ *لم تتم إضافة الشرح العربي لهذه الخطوة بعد.*\n\n$contentEn";
                            }

                            TextDirection actualTextDirection = showArabicLayout ? TextDirection.rtl : TextDirection.ltr;
                            Alignment actualAlignment = showArabicLayout ? Alignment.topRight : Alignment.topLeft;

                            return Container(
                              key: _stepKeys[index],
                              margin: const EdgeInsets.only(bottom: 20),
                              decoration: BoxDecoration(
                                color: QalamColors.cream,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: isCompleted ? QalamColors.sand : Colors.transparent, width: 1.5),
                              ),
                              child: ExpansionTile(
                                initiallyExpanded: index == 0,
                                tilePadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                iconColor: QalamColors.teal,
                                collapsedIconColor: QalamColors.teal,
                                title: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(color: QalamColors.teal, borderRadius: BorderRadius.circular(10)),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 16,
                                        backgroundColor: isCompleted ? Colors.green : QalamColors.sand,
                                        child: isCompleted
                                            ? const Icon(Icons.check, color: Colors.white, size: 18)
                                            : Text('${index + 1}', style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          title,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: QalamColors.cream),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                children: [
                                  Container(
                                    decoration: const BoxDecoration(
                                      border: BorderDirectional(start: BorderSide(color: QalamColors.teal, width: 2.5)),
                                    ),
                                    margin: const EdgeInsetsDirectional.only(start: 24),
                                    padding: const EdgeInsetsDirectional.only(start: 20, top: 10, bottom: 20, end: 16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Container(
                                          width: double.infinity,
                                          alignment: actualAlignment,
                                          child: Directionality(
                                            textDirection: actualTextDirection,
                                            child: MarkdownBody(
                                              data: displayContent,
                                              selectable: true,
                                              styleSheet: MarkdownStyleSheet(
                                                h1: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: QalamColors.teal),
                                                h2: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: QalamColors.teal),
                                                p: const TextStyle(fontSize: 14.5, height: 1.6, color: Colors.black87),
                                                strong: const TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal),
                                                listBullet: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold),
                                                tableBorder: TableBorder.all(color: QalamColors.teal.withValues(alpha: 0.5), width: 1.5),
                                                tableCellsPadding: const EdgeInsets.all(12),
                                              ),
                                              // 💡 الأيقونة ستظهر هنا فقط وفي مكان إدراجها ضمن النص
                                              imageBuilder: (uri, title, alt) {
                                                return _buildSmallGreenImageIcon(uri.toString());
                                              },
                                            ),
                                          ),
                                        ),

                                        const SizedBox(height: 15),

                                        // 💡 [تم حذف كود الصورة الثابتة هنا لكي لا تظهر بالأسفل أبداً]

                                        if (needsTranslation)
                                          Padding(
                                            padding: const EdgeInsets.only(top: 10.0, bottom: 20.0),
                                            child: ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: QalamColors.teal,
                                                foregroundColor: QalamColors.cream,
                                                elevation: 0,
                                                padding: const EdgeInsets.symmetric(vertical: 12),
                                              ),
                                              onPressed: (_isTranslating[id] ?? false)
                                                  ? null
                                                  : () => _translateAndSaveToSupabase(id, contentEn),
                                              icon: (_isTranslating[id] ?? false)
                                                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: QalamColors.cream))
                                                  : const Icon(Icons.auto_awesome),
                                              label: Text((_isTranslating[id] ?? false) ? 'جاري الشرح والحفظ...' : 'توليد الشرح الطبي وتثبيته في قاعدة البيانات (AI)'),
                                            ),
                                          ),

                                        Row(
                                          children: [
                                            Expanded(
                                              child: OutlinedButton.icon(
                                                onPressed: () => QalamAiService.askAI(
                                                  context,
                                                  title: 'محادثة حول: $title',
                                                  promptType: 'research_explain',
                                                  data: 'بناءً على هذا السياق، أجب على استفساراتي:\n$displayContent',
                                                ),
                                                icon: const Icon(Icons.chat_bubble_outline, size: 16),
                                                label: Text(_isGlobalArabic ? 'محادثة (AI)' : 'AI Chat'),
                                                style: OutlinedButton.styleFrom(
                                                    foregroundColor: QalamColors.teal,
                                                    side: const BorderSide(color: QalamColors.teal),
                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: ElevatedButton.icon(
                                                onPressed: () => _openQuizForStep(step['id'], title),
                                                icon: const Icon(Icons.quiz, size: 16),
                                                label: Text(_isGlobalArabic ? 'اختبار' : 'Quiz'),
                                                style: ElevatedButton.styleFrom(
                                                    backgroundColor: QalamColors.sand,
                                                    foregroundColor: QalamColors.teal,
                                                    elevation: 0,
                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton.icon(
                                            onPressed: () {
                                              setState(() {
                                                step['isCompleted'] = !isCompleted;
                                              });
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: isCompleted ? Colors.white : QalamColors.teal,
                                              foregroundColor: isCompleted ? Colors.red : QalamColors.cream,
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                            ),
                                            icon: Icon(isCompleted ? Icons.cancel : Icons.check_circle, size: 18),
                                            label: Text(
                                              isCompleted
                                                  ? (_isGlobalArabic ? 'تراجع عن الإكمال' : 'Mark as Incomplete')
                                                  : (_isGlobalArabic ? 'إتمام وفهم المحاضرة' : 'Mark as Completed'),
                                              style: const TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}