import 'package:flutter/material.dart';
import 'dart:async';
import '../services/competition_service.dart';
import 'leaderboard_screen.dart';
import '../qalam_ai_service.dart'; // 💡 استدعاء خدمة الذكاء الاصطناعي
import 'package:screen_protector/screen_protector.dart';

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
  int _correctAnswersCount = 0; // 💡 عداد الإجابات الصحيحة
  bool _isAnswered = false;
  String _selectedAnswer = '';

  List<Map<String, dynamic>> _questions = [];
  List<String> _currentOptions = [];
  bool _isLoading = true;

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
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _secureScreen() async {
    // منع التقاط الشاشة أو تسجيل الفيديو (ستظهر شاشة سوداء)
    await ScreenProtector.preventScreenshotOn();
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
      _correctAnswersCount++; // 💡 زيادة العداد للإجابة الصحيحة
    }

    if (_isTimed) {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) _goToNextQuestion();
      });
    }
  }

  void _handleTimeOut() {
    setState(() {
      _isAnswered = true;
      _selectedAnswer = '';
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) _goToNextQuestion();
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

  // 🏁 إنهاء الاختبار وعرض النتيجة
  void _finishQuiz() {
    if (widget.roomId.startsWith('bank_')) {
      // 💡 رسائل التحفيز والتوبيخ (للتدريب)
      double percentage = _questions.isEmpty ? 0 : (_correctAnswersCount / _questions.length) * 100;

      String feedbackTitle = '';
      String feedbackMessage = '';
      Color feedbackColor = Colors.green;
      IconData feedbackIcon = Icons.star;

      if (percentage >= 90) {
        feedbackTitle = 'امتياز! أداء مبهر 🌟';
        feedbackMessage = 'أداء يليق بطبيب متميز! أنت فخر للطب، استمر على هذا التألق والإبداع.';
        feedbackColor = Colors.green;
        feedbackIcon = Icons.military_tech;
      } else if (percentage >= 80) {
        feedbackTitle = 'جيد جداً! 👏';
        feedbackMessage = 'مستوى رائع جداً، معلوماتك الطبية ممتازة. بقي لك القليل لتصل للقمة!';
        feedbackColor = Colors.blue;
        feedbackIcon = Icons.thumb_up;
      } else if (percentage >= 50) {
        feedbackTitle = 'مقبول، ولكن.. ⚠️';
        feedbackMessage = 'نجحت، ولكنك تستطيع تقديم أداء أفضل. مريضك يستحق منك مراجعة أدق للمعلومات.';
        feedbackColor = Colors.orange;
        feedbackIcon = Icons.warning_amber_rounded;
      } else {
        feedbackTitle = 'رسوب! ❌';
        feedbackMessage = 'هذا المستوى لا يليق بك كطبيب! الأرواح ستكون بين يديك، اترك المشتتات وعد للمذاكرة بجدية فوراً!';
        feedbackColor = Colors.red;
        feedbackIcon = Icons.error_outline;
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFFE9E5D9),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          contentPadding: const EdgeInsets.all(25),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(feedbackIcon, color: feedbackColor, size: 60),
              const SizedBox(height: 15),
              Text(feedbackTitle, style: TextStyle(color: feedbackColor, fontWeight: FontWeight.bold, fontSize: 24)),
              const SizedBox(height: 10),
              Text('النتيجة: ${percentage.toInt()}%', style: const TextStyle(color: Color(0xFF145A5C), fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              Text(feedbackMessage, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Color(0xFF145A5C), height: 1.5)),
              const SizedBox(height: 25),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF145A5C),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    minimumSize: const Size(double.infinity, 45)),
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
                child: const Text('العودة للرئيسية', style: TextStyle(color: Color(0xFFE9E5D9), fontWeight: FontWeight.bold)),
              )
            ],
          ),
        ),
      );
    } else {
      // 💡 الانتقال للوحة الشرف (للمسابقة المباشرة)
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
    Future<void> _removeSecureScreen() async {
      // السماح بالتصوير مجدداً بعد انتهاء المسابقة
      await ScreenProtector.preventScreenshotOff();
    }

  Color _getButtonColor(String optionText) {
    if (!_isAnswered) return const Color(0xFFE9E5D9);

    final correctAnswer = _questions[_currentQuestionIndex]['correct_option'];

    if (optionText == correctAnswer) {
      return Colors.green.shade600;
    }

    if (optionText == _selectedAnswer && _selectedAnswer != correctAnswer) {
      return Colors.red.shade600;
    }

    return const Color(0xFFE9E5D9).withOpacity(0.5);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF145A5C),
        body: Center(child: CircularProgressIndicator(color: Color(0xFFDCCDB7))),
      );
    }

    if (_questions.isEmpty) {
      return const Scaffold(
        backgroundColor: Color(0xFF145A5C),
        body: Center(
          child: Text('لا توجد أسئلة متوفرة حالياً في هذا القسم', style: TextStyle(color: Color(0xFFE9E5D9), fontSize: 18)),
        ),
      );
    }

    final currentQ = _questions[_currentQuestionIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF145A5C),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('السؤال ${_currentQuestionIndex + 1} / ${_questions.length}', style: const TextStyle(color: Color(0xFFE9E5D9), fontSize: 18, fontWeight: FontWeight.bold)),
                  if (_isTimed)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(color: const Color(0xFFDCCDB7), borderRadius: BorderRadius.circular(20)),
                      child: Text('00:${_timeLeft.toString().padLeft(2, '0')}', style: const TextStyle(color: Color(0xFF145A5C), fontSize: 18, fontWeight: FontWeight.bold)),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(color: const Color(0xFFDCCDB7).withOpacity(0.2), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFDCCDB7))),
                      child: const Text('وضع التدريب (حر)', style: TextStyle(color: Color(0xFFDCCDB7), fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                ],
              ),
              const SizedBox(height: 25),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: const Color(0xFFDCCDB7), borderRadius: BorderRadius.circular(20)),
                child: Text(
                  currentQ['question_text'] ?? '',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF145A5C), height: 1.5),
                ),
              ),
              const SizedBox(height: 25),
              ..._currentOptions.map((optionText) => _buildOptionCard(optionText)),
              if (!_isTimed && _isAnswered) ...[
                const SizedBox(height: 15),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDCCDB7), foregroundColor: const Color(0xFF145A5C), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                  icon: const Icon(Icons.smart_toy_outlined, size: 24),
                  label: const Text('شرح السؤال بواسطة قلم AI', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  onPressed: () {
                    final fullQuestionData = '''
السؤال: ${currentQ['question_text']}
الخيارات:
1. ${currentQ['option_1']}
2. ${currentQ['option_2']}
3. ${currentQ['option_3']}
4. ${currentQ['option_4']}
الإجابة الصحيحة: ${currentQ['correct_option']}
إجابة الطالب: $_selectedAnswer
''';
                    QalamAiService.askAI(context, title: 'شرح السؤال - قلم AI', data: fullQuestionData, promptType: 'question_explain');
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFE9E5D9), side: const BorderSide(color: Color(0xFFDCCDB7), width: 1.5), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(_currentQuestionIndex < _questions.length - 1 ? 'السؤال التالي' : 'إنهاء الاختبار', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  onPressed: _goToNextQuestion,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard(String text) {
    final bool isCorrect = _isAnswered && text == _questions[_currentQuestionIndex]['correct_option'];
    final bool isWrongChoice = _isAnswered && text == _selectedAnswer && text != _questions[_currentQuestionIndex]['correct_option'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _getButtonColor(text),
          foregroundColor: (isCorrect || isWrongChoice) ? Colors.white : const Color(0xFF145A5C),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 0,
        ),
        onPressed: () => _submitAnswer(text),
        child: Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}