import 'package:flutter/material.dart';
import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/competition_service.dart';
import 'leaderboard_screen.dart';
import '../qalam_ai_service.dart';
import 'package:screen_protector/screen_protector.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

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
  final _supabase = Supabase.instance.client;

  int _timeLeft = 20;
  Timer? _timer;

  int _currentQuestionIndex = 0;
  int _totalScore = 0;
  int _correctAnswersCount = 0;
  int _totalTimeConsumed = 0;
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
      List<Map<String, dynamic>> questionsList = [];

      if (widget.roomId.startsWith('bank_')) {
        final parts = widget.roomId.split('_');
        String targetId = parts.length > 1 ? parts[1] : '';
        _questionLimit = parts.length >= 4 ? (int.tryParse(parts[2]) ?? 10) : 10;
        _isTimed = parts.length >= 4 ? parts[3] == '1' : true;

        List<dynamic> qResponse = [];
        if (targetId.isNotEmpty) {
          qResponse = await _supabase.from('questions').select().eq('lecture_id', targetId).limit(_questionLimit);
          if (qResponse.isEmpty) {
            qResponse = await _supabase.from('questions').select().eq('course_id', targetId).limit(_questionLimit);
          }
        }

        if (qResponse.isEmpty) {
          qResponse = await _supabase.from('questions').select().limit(_questionLimit);
        }

        questionsList = List<Map<String, dynamic>>.from(qResponse);

      } else {
        final sessionResponse = await _supabase
            .from('live_sessions')
            .select('question_ids')
            .eq('pin', widget.roomId)
            .maybeSingle();

        if (sessionResponse != null && sessionResponse['question_ids'] != null) {
          List<dynamic> qIds = sessionResponse['question_ids'];

          if (qIds.isNotEmpty) {
            List<String> stringIds = qIds.map((e) => e.toString()).toList();
            final qResponse = await _supabase
                .from('questions')
                .select()
                .filter('id', 'in', stringIds);

            questionsList = List<Map<String, dynamic>>.from(qResponse);
          }
        }
      }

      if (mounted) {
        setState(() {
          _questions = questionsList;
          _isLoading = false;
        });

        if (_questions.isNotEmpty) {
          _loadQuestion();
        }
      }
    } catch (e) {
      print('خطأ في جلب الأسئلة: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _secureScreen() async {
    if (!kIsWeb) {
      try {
        await ScreenProtector.preventScreenshotOn();
      } catch (_) {}
    }
  }

  Future<void> _removeSecureScreen() async {
    if (!kIsWeb) {
      try {
        await ScreenProtector.preventScreenshotOff();
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _removeSecureScreen();
    super.dispose();
  }

  void _loadQuestion() {
    _timeLeft = 20;
    _isAnswered = false;
    _selectedAnswer = '';

    final currentQ = _questions[_currentQuestionIndex];

    _currentOptions = [
      currentQ['option_1'] ?? currentQ['option_a'] ?? currentQ['optionA'] ?? '',
      currentQ['option_2'] ?? currentQ['option_b'] ?? currentQ['optionB'] ?? '',
      currentQ['option_3'] ?? currentQ['option_c'] ?? currentQ['optionC'] ?? '',
      currentQ['option_4'] ?? currentQ['option_d'] ?? currentQ['optionD'] ?? '',
    ];

    _currentOptions.removeWhere((opt) => opt.trim().isEmpty || opt.trim() == '-');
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

    _totalTimeConsumed += (20 - _timeLeft);

    setState(() {
      _isAnswered = true;
      _selectedAnswer = answer;
    });

    final correctAnswer = _questions[_currentQuestionIndex]['correct_option'] ?? _questions[_currentQuestionIndex]['correctOption'];

    if (answer == correctAnswer) {
      _totalScore += 100 + (_timeLeft * 10);
      _correctAnswersCount++;
    }

    if (_isTimed) {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) _goToNextQuestion();
      });
    }
  }

  void _handleTimeOut() {
    _totalTimeConsumed += 20;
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

  void _finishQuiz() {
    double percentage = _questions.isEmpty ? 0 : (_correctAnswersCount / _questions.length) * 100;

    String feedbackTitle = '';
    String feedbackMessage = '';
    Color feedbackColor = Colors.green;
    IconData feedbackIcon = Icons.star;

    if (percentage >= 90) {
      feedbackTitle = 'امتياز! أداء مبهر';
      feedbackMessage = 'أداء يليق بطبيب متميز! أنت فخر للطب، استمر على هذا التألق والإبداع.';
      feedbackColor = Colors.green;
      feedbackIcon = Icons.military_tech;
    } else if (percentage >= 80) {
      feedbackTitle = 'جيد جدا!';
      feedbackMessage = 'مستوى رائع جدا، معلوماتك الطبية ممتازة. بقي لك القليل لتصل للقمة!';
      feedbackColor = Colors.blue;
      feedbackIcon = Icons.thumb_up;
    } else if (percentage >= 50) {
      feedbackTitle = 'مقبول، ولكن..';
      feedbackMessage = 'نجحت، ولكنك تستطيع تقديم أداء أفضل. مريضك يستحق منك مراجعة أدق للمعلومات.';
      feedbackColor = Colors.orange;
      feedbackIcon = Icons.warning_amber_rounded;
    } else {
      feedbackTitle = 'رسوب!';
      feedbackMessage = 'هذا المستوى لا يليق بك كطبيب! الأرواح ستكون بين يديك، اترك المشتتات وعد للمذاكرة بجدية فورا!';
      feedbackColor = Colors.red;
      feedbackIcon = Icons.error_outline;
    }

    if (!widget.roomId.startsWith('bank_')) {
      _supabase.from('room_participants').update({
        'score': _totalScore,
        'correct_answers': _correctAnswersCount,
        'total_questions': _questions.length,
        'time_consumed_seconds': _totalTimeConsumed,
      }).match({
        'room_id': widget.roomId,
        'student_name': widget.studentName
      });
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
                if (widget.roomId.startsWith('bank_')) {
                  Navigator.of(context).pop();
                } else {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LeaderboardScreen(
                        finalScore: _totalScore,
                        correctAnswers: _correctAnswersCount,
                        totalQuestions: _questions.length,
                        timeConsumed: _totalTimeConsumed,
                        roomId: widget.roomId,
                        studentName: widget.studentName,
                      ),
                    ),
                  );
                }
              },
              child: Text(widget.roomId.startsWith('bank_') ? 'العودة للرئيسية' : 'الانتقال للوحة الشرف', style: const TextStyle(color: Color(0xFFE9E5D9), fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }

  Color _getButtonColor(String optionText) {
    if (!_isAnswered) return const Color(0xFFE9E5D9);

    final correctAnswer = _questions[_currentQuestionIndex]['correct_option'] ?? _questions[_currentQuestionIndex]['correctOption'];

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
      return Scaffold(
        backgroundColor: const Color(0xFF145A5C),
        appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
        body: const Center(
          child: Text('عفوا، لا توجد أسئلة متوفرة حاليا', style: TextStyle(color: Color(0xFFE9E5D9), fontSize: 18)),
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
الإجابة الصحيحة: ${currentQ['correct_option'] ?? currentQ['correctOption']}
إجابة الطالب: $_selectedAnswer
''';
                    QalamAiService.askAI(context, title: 'شرح السؤال', data: fullQuestionData, promptType: 'question_explain');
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
    final correctAnswer = _questions[_currentQuestionIndex]['correct_option'] ?? _questions[_currentQuestionIndex]['correctOption'];
    final bool isCorrect = _isAnswered && text == correctAnswer;
    final bool isWrongChoice = _isAnswered && text == _selectedAnswer && text != correctAnswer;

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