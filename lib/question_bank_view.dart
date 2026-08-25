import 'package:flutter/material.dart';
import 'qalam_ai_service.dart'; // استدعاء عقل الذكاء الاصطناعي
import 'theme/qalam_colors.dart'; // استدعاء الهوية البصرية الجديدة

class QuestionBankView extends StatefulWidget {
  const QuestionBankView({Key? key}) : super(key: key);

  @override
  State<QuestionBankView> createState() => _QuestionBankViewState();
}

class _QuestionBankViewState extends State<QuestionBankView> {
  bool isBatchAdmin = true;

  String selectedUniversity = 'جامعة صنعاء';
  String selectedCollege = 'كلية الطب والعلوم الصحية';
  String selectedBatch = 'الدفعة 40';
  String selectedLevel = 'المستوى الأول';
  String selectedSubject = 'علم التشريح (Anatomy)';

  final List<String> universities = ['جامعة صنعاء', 'جامعة عدن', 'جامعة تعز'];
  final List<String> colleges = ['كلية الطب والعلوم الصحية', 'كلية طب الأسنان', 'كلية الصيدلة'];
  final List<String> batches = ['الدفعة 39', 'الدفعة 40', 'الدفعة 41'];
  final List<String> levels = ['المستوى الأول', 'المستوى الثاني', 'المستوى الثالث'];
  final List<String> subjects = ['علم التشريح (Anatomy)', 'علم وظائف الأعضاء (Physiology)', 'الكيمياء الحيوية (Biochemistry)'];

  final List<Map<String, dynamic>> lectures = [
    {'title': 'تشريح الطرف العلوي (Upper Limb)', 'questionCount': 42},
    {'title': 'تشريح الطرف السفلي (Lower Limb)', 'questionCount': 30},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: QalamColors.teal, // الخلفية الزيتية الأساسية للمنظومة
      child: SafeArea(
        child: Scaffold(
          backgroundColor: QalamColors.teal,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // قسم الإعداد (Dropdowns) بلون كريمي أنيق مستوحى من التصميم
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: QalamColors.cream,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: Text(
                        'الإعداد (BANK MCQ)',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: QalamColors.teal),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(child: _buildDropdown(selectedUniversity, universities, (val) => setState(() => selectedUniversity = val!))),
                        const SizedBox(width: 10),
                        Expanded(child: _buildDropdown(selectedCollege, colleges, (val) => setState(() => selectedCollege = val!))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _buildDropdown(selectedBatch, batches, (val) => setState(() => selectedBatch = val!))),
                        const SizedBox(width: 10),
                        Expanded(child: _buildDropdown(selectedLevel, levels, (val) => setState(() => selectedLevel = val!))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _buildDropdown(selectedSubject, subjects, (val) => setState(() => selectedSubject = val!)),
                  ],
                ),
              ),

              // عنوان مواضيع المادة
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('مواضيع المادة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: QalamColors.cream)),
                    Text('${lectures.length} مواضيع', style: const TextStyle(color: QalamColors.sand, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),

              // قائمة المحاضرات/المواضيع
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: lectures.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final lecture = lectures[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: QalamColors.cream,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        title: Text(lecture['title'], style: const TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal)),
                        subtitle: Text('عدد الأسئلة: ${lecture['questionCount']}', style: TextStyle(color: QalamColors.teal.withOpacity(0.7))),
                        trailing: const Icon(Icons.arrow_forward_ios, color: QalamColors.teal, size: 16),
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => QuizScreen(topicTitle: lecture['title'])));
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          floatingActionButton: isBatchAdmin
              ? FloatingActionButton.extended(
            onPressed: () {},
            backgroundColor: QalamColors.sand,
            icon: const Icon(Icons.add, color: QalamColors.teal),
            label: const Text('إضافة أسئلة', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
          )
              : null,
        ),
      ),
    );
  }

  Widget _buildDropdown(String currentValue, List<String> items, Function(String?) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: QalamColors.teal.withOpacity(0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: currentValue,
          dropdownColor: QalamColors.cream,
          icon: const Icon(Icons.arrow_drop_down, color: QalamColors.teal),
          items: items.map((String value) => DropdownMenuItem<String>(
              value: value,
              child: Text(value, style: const TextStyle(fontSize: 13, color: QalamColors.teal), overflow: TextOverflow.ellipsis)
          )).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ============================================================================
// شاشة عرض الأسئلة (Quiz Screen) مع محاكي الذكاء الاصطناعي للشرح
// ============================================================================
class QuizScreen extends StatefulWidget {
  final String topicTitle;
  const QuizScreen({Key? key, required this.topicTitle}) : super(key: key);

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  String? selectedOption;
  bool isAnswered = false;

  final String questionText = 'A 45-year-old man presents with inability to extend his wrist and fingers (Wrist drop) after a mid-shaft humeral fracture. Which nerve is most likely injured?';
  final List<String> options = ['A) Median nerve', 'B) Radial nerve', 'C) Ulnar nerve', 'D) Axillary nerve'];
  final String correctAnswer = 'B) Radial nerve';

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr, // الأسئلة الطبية بالإنجليزية
      child: Scaffold(
        backgroundColor: QalamColors.teal,
        appBar: AppBar(
          backgroundColor: QalamColors.teal,
          elevation: 0,
          title: Text(widget.topicTitle, style: const TextStyle(color: QalamColors.cream, fontSize: 16)),
          iconTheme: const IconThemeData(color: QalamColors.cream),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Question 1 / 42', style: TextStyle(color: QalamColors.cream.withOpacity(0.7), fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),

              // بطاقة السؤال الكريمية الأنيقة
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: QalamColors.cream,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                    questionText,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.5, color: QalamColors.teal)
                ),
              ),
              const SizedBox(height: 30),

              // الخيارات
              ...options.map((option) {
                bool isCorrect = option == correctAnswer;
                bool isSelected = option == selectedOption;

                Color getOptionColor() {
                  if (!isAnswered) return QalamColors.cream;
                  if (isCorrect) return Colors.green.shade100;
                  if (isSelected && !isCorrect) return Colors.red.shade100;
                  return QalamColors.cream;
                }

                Color getBorderColor() {
                  if (!isAnswered) return Colors.transparent;
                  if (isCorrect) return Colors.green;
                  if (isSelected && !isCorrect) return Colors.red;
                  return Colors.transparent;
                }

                return GestureDetector(
                  onTap: () {
                    if (!isAnswered) {
                      setState(() {
                        selectedOption = option;
                        isAnswered = true;
                      });
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: getOptionColor(),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: getBorderColor(), width: 2),
                    ),
                    child: Row(
                      children: [
                        Expanded(child: Text(option, style: const TextStyle(fontSize: 16, color: QalamColors.teal, fontWeight: FontWeight.w500))),
                        if (isAnswered && isCorrect) const Icon(Icons.check_circle, color: Colors.green),
                        if (isAnswered && isSelected && !isCorrect) const Icon(Icons.cancel, color: Colors.red),
                      ],
                    ),
                  ),
                );
              }).toList(),

              const Spacer(),

              // زر الشرح بالذكاء الاصطناعي
              if (isAnswered)
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        QalamAiService.askAI(
                          context,
                          title: 'شرح السؤال الطبي',
                          promptType: 'question_explain',
                          data: questionText,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: QalamColors.sand,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.auto_awesome, color: QalamColors.teal),
                      label: const Text('اشرح لي هذا السؤال (AI)', style: TextStyle(color: QalamColors.teal, fontSize: 16, fontWeight: FontWeight.bold)),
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