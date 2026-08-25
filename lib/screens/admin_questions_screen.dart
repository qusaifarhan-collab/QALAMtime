import 'package:flutter/material.dart';
import '../theme/qalam_colors.dart';
// import '../services/database_service.dart'; // فعّله عند ربط قاعدة البيانات
// import '../models/lecture_model.dart';      // فعّله عند استخدام الموديل
// import '../models/question_model.dart';     // فعّله عند استخدام الموديل

class AdminQuestionsScreen extends StatefulWidget {
  // final Lecture lecture; // سيتم تفعيلها لاحقاً
  final String lectureTitle; // استخدمت نص عادي مؤقتاً لكي يشتغل معك الآن بدون أخطاء

  const AdminQuestionsScreen({Key? key, required this.lectureTitle}) : super(key: key);

  @override
  State<AdminQuestionsScreen> createState() => _AdminQuestionsScreenState();
}

class _AdminQuestionsScreenState extends State<AdminQuestionsScreen> {
  // متحكمات النصوص لجميع حقول السؤال
  final TextEditingController _qController = TextEditingController();
  final TextEditingController _optAController = TextEditingController();
  final TextEditingController _optBController = TextEditingController();
  final TextEditingController _optCController = TextEditingController();
  final TextEditingController _optDController = TextEditingController();
  final TextEditingController _expController = TextEditingController();

  String _correctOption = 'A'; // الإجابة الصحيحة الافتراضية

  // قائمة وهمية للتجربة (استبدلها لاحقاً بجلب البيانات من القاعدة)
  final List<Map<String, dynamic>> _questions = [];
  bool _isLoading = false;

  void _showAddDialog() {
    // تنظيف الحقول عند فتح النافذة
    _qController.clear();
    _optAController.clear();
    _optBController.clear();
    _optCController.clear();
    _optDController.clear();
    _expController.clear();
    _correctOption = 'A';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            backgroundColor: QalamColors.cream,
            insetPadding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.add_circle, color: QalamColors.teal),
                      SizedBox(width: 10),
                      Text('إضافة سؤال جديد للبنك', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: QalamColors.teal)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(_qController, 'نص السؤال', maxLines: 3),
                  const SizedBox(height: 12),
                  _buildTextField(_optAController, 'الخيار A'),
                  const SizedBox(height: 12),
                  _buildTextField(_optBController, 'الخيار B'),
                  const SizedBox(height: 12),
                  _buildTextField(_optCController, 'الخيار C'),
                  const SizedBox(height: 12),
                  _buildTextField(_optDController, 'الخيار D'),
                  const SizedBox(height: 16),
                  const Text('الإجابة الصحيحة:', style: TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _correctOption,
                    dropdownColor: QalamColors.cream,
                    icon: const Icon(Icons.arrow_drop_down, color: QalamColors.teal),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: QalamColors.sand)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: QalamColors.sand.withOpacity(0.5))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: QalamColors.teal, width: 2)),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'A', child: Text('الخيار A', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold))),
                      DropdownMenuItem(value: 'B', child: Text('الخيار B', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold))),
                      DropdownMenuItem(value: 'C', child: Text('الخيار C', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold))),
                      DropdownMenuItem(value: 'D', child: Text('الخيار D', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold))),
                    ],
                    onChanged: (value) => setStateDialog(() => _correctOption = value!),
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(_expController, 'الشرح الطبي / ملاحظات الذكاء الاصطناعي', maxLines: 2),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('إلغاء', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                      const SizedBox(width: 15),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: QalamColors.teal,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          // محاكاة حفظ السؤال محلياً لترى النتيجة
                          if (_qController.text.isNotEmpty && _optAController.text.isNotEmpty) {
                            setState(() {
                              _questions.add({
                                'q': _qController.text,
                                'a': _optAController.text,
                                'b': _optBController.text,
                                'c': _optCController.text,
                                'd': _optDController.text,
                                'correct': _correctOption,
                                'exp': _expController.text,
                              });
                            });
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ السؤال في البنك بنجاح!'), backgroundColor: QalamColors.teal));
                          }
                        },
                        child: const Text('حفظ السؤال', style: TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // دالة مساعدة لبناء حقول النص بشكل أنيق
  Widget _buildTextField(TextEditingController controller, String label, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: QalamColors.teal),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: QalamColors.teal.withOpacity(0.6)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: QalamColors.sand)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: QalamColors.sand.withOpacity(0.5))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: QalamColors.teal, width: 2)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: QalamColors.teal,
        appBar: AppBar(
          title: Text('أسئلة: ${widget.lectureTitle}', style: const TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold)),
          backgroundColor: QalamColors.teal,
          elevation: 0,
          iconTheme: const IconThemeData(color: QalamColors.cream),
          centerTitle: true,
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _showAddDialog,
          label: const Text('إضافة سؤال', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 16)),
          icon: const Icon(Icons.add_task, color: QalamColors.teal),
          backgroundColor: QalamColors.sand,
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: QalamColors.sand))
            : _questions.isEmpty
            ? const Center(
          child: Text(
            'لا توجد أسئلة في هذا القسم حالياً.\nابدأ بإضافة أسئلة للبنك!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: QalamColors.cream, height: 1.5, fontWeight: FontWeight.bold),
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _questions.length,
          itemBuilder: (context, index) {
            final q = _questions[index];
            return Card(
              color: QalamColors.cream,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: QalamColors.sand, width: 1.5)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('س ${index + 1}: ${q['q']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: QalamColors.teal, height: 1.4)),
                    const Divider(color: QalamColors.sand, height: 24, thickness: 1),
                    _buildOptionText('A', q['a'], q['correct']),
                    _buildOptionText('B', q['b'], q['correct']),
                    _buildOptionText('C', q['c'], q['correct']),
                    _buildOptionText('D', q['d'], q['correct']),
                    if (q['exp'].toString().isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: QalamColors.teal.withOpacity(0.05), borderRadius: BorderRadius.circular(8)),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.lightbulb, color: QalamColors.sand, size: 20),
                            const SizedBox(width: 8),
                            Expanded(child: Text('الشرح: ${q['exp']}', style: const TextStyle(fontSize: 13, color: QalamColors.teal, height: 1.4))),
                          ],
                        ),
                      )
                    ]
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // دالة لعرض الخيارات وتلوين الإجابة الصحيحة بالأخضر
  Widget _buildOptionText(String letter, String text, String correct) {
    bool isCorrect = letter == correct;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        '$letter) $text',
        style: TextStyle(
          color: isCorrect ? Colors.green.shade700 : QalamColors.teal.withOpacity(0.8),
          fontWeight: isCorrect ? FontWeight.bold : FontWeight.w500,
          fontSize: 15,
        ),
      ),
    );
  }
}