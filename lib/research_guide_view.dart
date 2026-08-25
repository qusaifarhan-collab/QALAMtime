import 'package:flutter/material.dart';
import 'qalam_ai_service.dart'; // استدعاء عقل الذكاء الاصطناعي
import 'theme/qalam_colors.dart'; // استدعاء الهوية البصرية

class ResearchGuideView extends StatefulWidget {
  const ResearchGuideView({super.key});

  @override
  State<ResearchGuideView> createState() => _ResearchGuideViewState();
}

class _ResearchGuideViewState extends State<ResearchGuideView> {
  final List<Map<String, dynamic>> _steps = [
    {
      'stepNum': '1',
      'title': 'Literature Review',
      'content': 'في هذه الخطوة، يجب عليك تحديد المشكلة العلمية التي تود دراستها. الفكرة الجيدة هي أساس البحث الناجح.',
      'hasImage': true,
      'imageCaption': 'مخطط يوضح كيفية توليد الأفكار',
      'hasLink': true,
      'linkTitle': 'موقع PubMed للبحث عن الأوراق العلمية',
      'linkUrl': 'https://pubmed.ncbi.nlm.nih.gov/',
      'hasVideo': false,
      'isCompleted': true, // الخطوة الأولى منجزة في التصميم
    },
    {
      'stepNum': '2',
      'title': 'Study Design',
      'content': 'قم بجمع الأبحاث السابقة التي تحدثت عن نفس الموضوع لمعرفة ما توصل إليه الآخرون وتحديد الفجوة البحثية.',
      'hasImage': false,
      'hasLink': false,
      'hasVideo': true,
      'videoTitle': 'فيديو تعليمي: كيف تكتب مراجعة علمية؟',
      'videoUrl': 'https://youtube.com/...',
      'isCompleted': false,
    },
    {
      'stepNum': '3',
      'title': 'Locked: Data Collection',
      'content': 'جمع البيانات والمعلومات الميدانية أو المخبرية وفق منهجية علمية دقيقة.',
      'hasImage': false,
      'hasLink': false,
      'hasVideo': false,
      'isCompleted': false,
      'isLocked': true,
    },
    {
      'stepNum': '4',
      'title': 'Locked: Statistical Analysis',
      'content': 'تحليل النتائج واختبار الفرضيات باستخدام البرامج الإحصائية المناسبة.',
      'hasImage': false,
      'hasLink': false,
      'hasVideo': false,
      'isCompleted': false,
      'isLocked': true,
    },
    {
      'stepNum': '5',
      'title': 'Locked: Peer Review Submission',
      'content': 'إعداد مسودة البحث النهائية وتقديمها للمجلات العلمية المحكمة.',
      'hasImage': false,
      'hasLink': false,
      'hasVideo': false,
      'isCompleted': false,
      'isLocked': true,
    },
  ];

  double get progressPercentage {
    int completedSteps = _steps.where((step) => step['isCompleted'] == true).length;
    return _steps.isEmpty ? 0.0 : (completedSteps / _steps.length);
  }

  void _launchURL(String url) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('سيتم فتح الرابط: $url')));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: QalamColors.teal, // الخلفية الزيتية الموحدة للمنظومة
      child: SafeArea(
        child: Column(
          children: [
            // العنوان الرئيسي والعنوان الفرعي (مستوحى من تصميمك screen7.png)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20.0),
              child: Column(
                children: [
                  Text(
                    'Scientific Research Roadmap',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: QalamColors.cream, letterSpacing: 1.1),
                  ),
                  SizedBox(height: 5),
                  Text(
                    '10 Steps to Write a Research Paper',
                    style: TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                ],
              ),
            ),

            // قائمة الخطوات بتصميم الخريطة المتصلة (Roadmap)
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                itemCount: _steps.length,
                itemBuilder: (context, index) {
                  final step = _steps[index];
                  bool isCompleted = step['isCompleted'];
                  bool isLocked = step['isLocked'] ?? false;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // عمود الأرقام والأيقونات الجانبية مع الخط الواصل
                        Column(
                          children: [
                            Container(
                              width: 45,
                              height: 45,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isCompleted ? QalamColors.cream : QalamColors.teal.withOpacity(0.8),
                                border: Border.all(color: QalamColors.cream, width: 2),
                              ),
                              child: Center(
                                child: isCompleted
                                    ? const Icon(Icons.check, color: QalamColors.teal, size: 24)
                                    : isLocked
                                    ? const Icon(Icons.lock_outline, color: Colors.white54, size: 20)
                                    : Text(
                                  step['stepNum'],
                                  style: const TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                              ),
                            ),
                            // خط الوصل العمودي بين الدوائر (لا يظهر في العنصر الأخير)
                            if (index < _steps.length - 1)
                              Container(
                                width: 3,
                                height: 70,
                                color: QalamColors.cream.withOpacity(0.4),
                              ),
                          ],
                        ),
                        const SizedBox(width: 15),

                        // محتوى البطاقة الرئيسي
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: isCompleted || !isLocked ? QalamColors.cream : QalamColors.teal.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isCompleted ? QalamColors.sand : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: ExpansionTile(
                              tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              iconColor: QalamColors.teal,
                              collapsedIconColor: isLocked ? Colors.white54 : QalamColors.teal,
                              title: Text(
                                step['title'],
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: isLocked ? Colors.white70 : QalamColors.teal,
                                ),
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        step['content'],
                                        style: TextStyle(fontSize: 14, height: 1.5, color: QalamColors.teal.withOpacity(0.8)),
                                      ),
                                      const SizedBox(height: 15),

                                      // الروابط أو الفيديوهات إن وجدت
                                      if (step['hasLink'] == true) ...[
                                        InkWell(
                                          onTap: () => _launchURL(step['linkUrl']),
                                          child: Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: QalamColors.teal.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(Icons.language, color: QalamColors.teal, size: 18),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    step['linkTitle'],
                                                    style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 13),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                      ],

                                      // زر مساعدة الذكاء الاصطناعي
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton.icon(
                                          onPressed: () => QalamAiService.askAI(
                                              context,
                                              title: 'شرح الخطوة',
                                              promptType: 'research_explain',
                                              data: step['title']
                                          ),
                                          icon: const Icon(Icons.auto_awesome, size: 18),
                                          label: const Text('اشرح لي هذه الخطوة (AI)'),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: QalamColors.teal,
                                            side: const BorderSide(color: QalamColors.teal),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),

                                      // زر اكتمال الخطوة
                                      if (!isLocked)
                                        SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton.icon(
                                            onPressed: () {
                                              setState(() {
                                                step['isCompleted'] = !step['isCompleted'];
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
                                                isCompleted ? 'تراجع عن الإكمال' : 'تم إتمام الخطوة بنجاح',
                                                style: const TextStyle(fontWeight: FontWeight.bold)
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}