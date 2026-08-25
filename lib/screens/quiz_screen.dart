import 'package:flutter/material.dart';
import 'dart:async';
//import 'package:flutter_windowmanager/flutter_windowmanager.dart';
import '../services/competition_service.dart';
import 'leaderboard_screen.dart';

class QuizScreen extends StatefulWidget {
  final String roomId;
  final String studentName;

  const QuizScreen({
    super.key,
    required this.roomId,
    required this.studentName,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final CompetitionService _competitionService = CompetitionService();

  int _timeLeft = 20;
  Timer? _timer;

  int _currentQuestionIndex = 0;
  int _totalScore = 0;
  bool _isAnswered = false;
  String _selectedAnswer = '';

  List<Map<String, dynamic>> _questions = [];
  List<String> _currentOptions = [];
  bool _isLoading = true;

  // إعدادات وضع التدريب الذاتي
  bool _isTimed = true;
  int _questionLimit = 10;

  @override
  void initState() {
    super.initState();
    _secureScreen();
    _fetchQuestionsFromServer();
  }

  Future<void> _fetchQuestionsFromServer() async {
    try {
      List<Map<String, dynamic>> questions = [];

      if (widget.roomId.startsWith('bank_')) {
        // قراءة الإعدادات الممرضة داخل الـ roomId: bank_subjectId_count_isTimed_year
        final parts = widget.roomId.split('_');
        if (parts.length >= 4) {
          final subjectId = parts[1];
          _questionLimit = int.tryParse(parts[2]) ?? 10;
          _isTimed = parts[3] == '1';

          questions = await _competitionService.getBankQuestions(subjectId, limit: _questionLimit);
        } else {
          final subjectId = parts.length > 1 ? parts[1] : '';
          questions = await _competitionService.getBankQuestions(subjectId);
        }
      } else {
        final quizId = await _competitionService.getFirstQuizId();
        if (quizId != null) {
          questions = await _competitionService.getLiveQuestions(quizId);
        }
      }

      if (mounted) {
        setState(() {
          _questions = questions;
          _isLoading = false;
        });

        if (_questions.isNotEmpty) {
          _loadQuestion();
        }
      }
    } catch (e) {
      print('Error fetching questions: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _secureScreen() async {
   // await FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
  }

  void _loadQuestion() {
    _timeLeft = 20;
    _isAnswered = false;
    _selectedAnswer = '';

    final currentQ = _questions[_currentQuestionIndex];

    _currentOptions = [
      currentQ['option_1'],
      currentQ['option_2'],
      currentQ['option_3'],
      currentQ['option_4'],
    ];

    _currentOptions.shuffle();

    // تشغيل العداد فقط إذا اختار الطالب الاختبار بوقت
    if (_isTimed) {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        _timer?.cancel();
        _handleTimeOut();
      }
    });
  }

  void _submitAnswer(String answer) {
    if (_isAnswered) return;

    _timer?.cancel();
    setState(() {
      _isAnswered = true;
      _selectedAnswer = answer;
    });

    final correctAnswer = _questions[_currentQuestionIndex]['correct_option'];

    if (answer == correctAnswer) {
      _totalScore += 100 + (_timeLeft * 10);
    }

    Future.delayed(const Duration(seconds: 2), () {
      _goToNextQuestion();
    });
  }

  void _handleTimeOut() {
    setState(() {
      _isAnswered = true;
      _selectedAnswer = '';
    });
    Future.delayed(const Duration(seconds: 2), () {
      _goToNextQuestion();
    });
  }

  void _goToNextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
      _loadQuestion();
    } else {
      _finishQuiz();
    }
  }

  void _finishQuiz() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    if (widget.roomId.startsWith('bank_')) {
      // إظهار نافذة النتيجة الفورية للتدريب الذاتي
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFFDCCDB7),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'انتهى التدريب!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold),
          ),
          content: Text(
            'أحسنت يا ${widget.studentName}!\n\nمجموع نقاطك: $_totalScore',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, color: Color(0xFF145A5C)),
          ),
          actions: [
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF145A5C)),
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
                child: const Text('موافق', style: TextStyle(color: Color(0xFFE9E5D9))),
              ),
            )
          ],
        ),
      );
    } else {
      // الانتقال لوحة الصدارة في المسابقات المباشرة
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => LeaderboardScreen(
            finalScore: _totalScore,
            roomId: widget.roomId,
            studentName: widget.studentName,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _removeSecureScreen();
    super.dispose();
  }

  Future<void> _removeSecureScreen() async {
   // await FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
  }

  Color _getButtonColor(String optionText) {
    if (!_isAnswered) return const Color(0xFFE9E5D9);

    final correctAnswer = _questions[_currentQuestionIndex]['correct_option'];

    if (optionText == correctAnswer) {
      return Colors.green;
    }

    if (optionText == _selectedAnswer && _selectedAnswer != correctAnswer) {
      return Colors.red;
    }

    return const Color(0xFFE9E5D9);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF145A5C),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFDCCDB7)),
        ),
      );
    }

    if (_questions.isEmpty) {
      return const Scaffold(
        backgroundColor: Color(0xFF145A5C),
        body: Center(
          child: Text(
            'لا توجد أسئلة متوفرة حالياً في هذا القسم',
            style: TextStyle(color: Color(0xFFE9E5D9), fontSize: 18),
          ),
        ),
      );
    }

    final currentQ = _questions[_currentQuestionIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF145A5C),
      body: GestureDetector(
        onLongPress: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('يُمنع محاولة نسخ محتوى الاختبار!'),
              backgroundColor: Colors.red,
            ),
          );
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'السؤال ${_currentQuestionIndex + 1} / ${_questions.length}',
                      style: const TextStyle(
                        color: Color(0xFFE9E5D9),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    // عرض مؤقت الوقت أو عبارة تدريب حر
                    if (_isTimed)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCCDB7),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '00:${_timeLeft.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            color: Color(0xFF145A5C),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCCDB7).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFDCCDB7)),
                        ),
                        child: const Text(
                          'تدريب حر (بدون وقت)',
                          style: TextStyle(color: Color(0xFFDCCDB7), fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCCDB7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    currentQ['question_text'],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF145A5C),
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                ..._currentOptions.map((optionText) => _buildOptionCard(optionText)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _getButtonColor(text),
          foregroundColor: const Color(0xFF145A5C),
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 0,
        ),
        onPressed: () => _submitAnswer(text),
        child: Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}