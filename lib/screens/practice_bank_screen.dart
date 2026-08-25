import 'package:flutter/material.dart';
import '../services/competition_service.dart';
import 'quiz_screen.dart';

class PracticeBankScreen extends StatefulWidget {
  final String studentName;

  const PracticeBankScreen({super.key, required this.studentName});

  @override
  State<PracticeBankScreen> createState() => _PracticeBankScreenState();
}

class _PracticeBankScreenState extends State<PracticeBankScreen> {
  final CompetitionService _competitionService = CompetitionService();
  List<Map<String, dynamic>> _quizzes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPracticeQuizzes();
  }

  Future<void> _loadPracticeQuizzes() async {
    final quizzes = await _competitionService.getArchivedQuizzes();
    if (mounted) {
      setState(() {
        _quizzes = quizzes;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF145A5C),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'بنك الأسئلة والتدريب الذاتي',
          style: TextStyle(color: Color(0xFFE9E5D9), fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCCDB7)))
          : _quizzes.isEmpty
          ? const Center(
        child: Text(
          'لا توجد اختبارات متاحة حالياً',
          style: TextStyle(color: Color(0xFFE9E5D9), fontSize: 18),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _quizzes.length,
        itemBuilder: (context, index) {
          final quiz = _quizzes[index];
          return Card(
            color: const Color(0xFFE9E5D9),
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quiz['title'] ?? 'اختبار طبي',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF145A5C),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    quiz['description'] ?? 'تدريب على الحالات والأسئلة السابقة',
                    style: TextStyle(
                      fontSize: 14,
                      color: const Color(0xFF145A5C).withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF145A5C),
                        foregroundColor: const Color(0xFFE9E5D9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => QuizScreen(
                              roomId: 'practice_${quiz['id']}',
                              studentName: widget.studentName,
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        'بدء التدريب الفردي',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}