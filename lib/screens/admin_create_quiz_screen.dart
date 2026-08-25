import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/qalam_colors.dart';

// كلاس مساعد لحفظ بيانات كل سؤال داخل الشاشة
class QuestionInput {
  TextEditingController questionText = TextEditingController();
  TextEditingController optionA = TextEditingController();
  TextEditingController optionB = TextEditingController();
  TextEditingController optionC = TextEditingController();
  TextEditingController optionD = TextEditingController();
  TextEditingController explanation = TextEditingController();
  String correctOption = 'A'; // الإجابة الصحيحة الافتراضية
}

class AdminCreateQuizScreen extends StatefulWidget {
  const AdminCreateQuizScreen({super.key});

  @override
  State<AdminCreateQuizScreen> createState() => _AdminCreateQuizScreenState();
}

class _AdminCreateQuizScreenState extends State<AdminCreateQuizScreen> {
  final _supabase = Supabase.instance.client;
  final TextEditingController _quizTitleController = TextEditingController();

  // خيارات التصنيف
  String _selectedSubject = 'Anatomy';
  String _selectedLevel = 'Level 1';
  bool _bankPrivacy = true; // خيار إخفاء الأسئلة كافتراضي للمسابقة

  final List<String> subjects = ['Anatomy', 'Physiology', 'Biochemistry', 'Pathology'];
  final List<String> levels = ['Level 1', 'Level 2', 'Level 3'];

  final List<QuestionInput> _questions = [QuestionInput()];
  bool _isLoading = false;

  void _addQuestion() {
    setState(() {
      _questions.add(QuestionInput());
    });
  }

  void _removeQuestion(int index) {
    if (_questions.length > 1) {
      setState(() {
        _questions.removeAt(index);
      });
    }
  }

  Future<void> _saveQuizPack() async {
    if (_quizTitleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الرجاء إدخال عنوان الحزمة!')));
      return;
    }

    setState(() { _isLoading = true; });

    try {
      // 1. إنشاء الحزمة/المسابقة في قاعدة البيانات
      final quizResponse = await _supabase.from('live_quizzes').insert({
        'title': _quizTitleController.text.trim(),
        'subject': _selectedSubject,
        'level': _selectedLevel,
        'is_private': _bankPrivacy, // يحدد هل هي حصرية للمسابقة أم تظهر في البنك
      }).select().single();

      final quizId = quizResponse['id'];

      // 2. تجميع وتجهيز الأسئلة
      final List<Map<String, dynamic>> questionsData = _questions.map((q) {
        return {
          'quiz_id': quizId,
          'question_text': q.questionText.text.trim(),
          'option_a': q.optionA.text.trim(),
          'option_b': q.optionB.text.trim(),
          'option_c': q.optionC.text.trim(),
          'option_d': q.optionD.text.trim(),
          'correct_option': q.correctOption,
          'explanation': q.explanation.text.trim(), // الشرح الطبي المساعد
        };
      }).toList();

      // 3. رفع الأسئلة دفعة واحدة
      await _supabase.from('live_questions').insert(questionsData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم رفع حزمة الأسئلة بنجاح! 🚀')));
        Navigator.pop(context); // العودة للوحة المشرف
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ أثناء الحفظ: $e')));
      }
    } finally {
      if (mounted) { setState(() { _isLoading = false; }); }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr, // الواجهة بالإنجليزي لدعم المصطلحات الطبية
      child: Scaffold(
        backgroundColor: QalamColors.teal,
        appBar: AppBar(
          title: const Text('Create QALAM-Q Pack', style: TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold)),
          backgroundColor: QalamColors.teal,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: QalamColors.cream),
          actions: [
            if (_isLoading)
              const Padding(padding: EdgeInsets.all(16.0), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: QalamColors.sand, strokeWidth: 2)))
            else
              IconButton(icon: const Icon(Icons.check_circle, color: QalamColors.sand, size: 28), onPressed: _saveQuizPack),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
              const SizedBox(height: 10),
              // إعدادات الحزمة (العنوان، المادة، والمستوى)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: QalamColors.cream, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    TextField(
                      controller: _quizTitleController,
                      style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        hintText: 'Pack Title (e.g. Upper Limb Quiz 1)',
                        hintStyle: TextStyle(color: QalamColors.teal.withOpacity(0.5)),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _buildDropdown(_selectedSubject, subjects, (val) => setState(() => _selectedSubject = val!))),
                        const SizedBox(width: 10),
                        Expanded(child: _buildDropdown(_selectedLevel, levels, (val) => setState(() => _selectedLevel = val!))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // خيار الحصرية للبنك
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(color: QalamColors.teal.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Bank Privacy (Hide before live)', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 13)),
                          Switch(
                            value: _bankPrivacy,
                            activeColor: QalamColors.teal,
                            onChanged: (val) => setState(() => _bankPrivacy = val),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // قائمة الأسئلة (نماذج إدخال متكررة)
              Expanded(
                child: ListView.builder(
                  itemCount: _questions.length,
                  itemBuilder: (context, index) {
                    final q = _questions[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: QalamColors.sand, width: 1.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Question ${index + 1}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: QalamColors.teal)),
                              if (_questions.length > 1)
                                IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _removeQuestion(index)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _buildTextField(q.questionText, 'Write the medical question here...', maxLines: 3),
                          const SizedBox(height: 15),

                          // الخيارات الأربعة
                          _buildOptionRow('A', q.optionA, q.correctOption, (val) => setState(() => q.correctOption = val)),
                          _buildOptionRow('B', q.optionB, q.correctOption, (val) => setState(() => q.correctOption = val)),
                          _buildOptionRow('C', q.optionC, q.correctOption, (val) => setState(() => q.correctOption = val)),
                          _buildOptionRow('D', q.optionD, q.correctOption, (val) => setState(() => q.correctOption = val)),

                          const SizedBox(height: 15),
                          // الشرح المرفق للذكاء الاصطناعي
                          _buildTextField(q.explanation, 'Explanation (AI Notes)...', maxLines: 2),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),

              // زر إضافة سؤال جديد
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: QalamColors.sand,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _addQuestion,
                  icon: const Icon(Icons.add, color: QalamColors.teal),
                  label: const Text('Add Another Question', style: TextStyle(color: QalamColors.teal, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(String currentValue, List<String> items, Function(String?) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: currentValue,
          icon: const Icon(Icons.arrow_drop_down, color: QalamColors.teal),
          items: items.map((String value) => DropdownMenuItem<String>(value: value, child: Text(value, style: const TextStyle(fontSize: 14, color: QalamColors.teal)))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: QalamColors.teal),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: QalamColors.teal.withOpacity(0.4)),
        filled: true,
        fillColor: QalamColors.cream.withOpacity(0.3),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildOptionRow(String letter, TextEditingController controller, String correctOption, Function(String) onSelect) {
    bool isCorrect = correctOption == letter;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => onSelect(letter),
            child: CircleAvatar(
              radius: 15,
              backgroundColor: isCorrect ? Colors.green : Colors.grey.shade300,
              child: Text(letter, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: _buildTextField(controller, 'Option $letter')),
        ],
      ),
    );
  }
}