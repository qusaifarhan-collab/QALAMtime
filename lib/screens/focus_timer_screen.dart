import 'package:flutter/material.dart';
import 'dart:async';
import '../theme/qalam_colors.dart';

class FocusTimerScreen extends StatefulWidget {
  const FocusTimerScreen({super.key});

  @override
  State<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends State<FocusTimerScreen> {
  final List<int> timeOptions = [15, 25, 45, 60, 90, 120, 180];
  int _selectedMinutes = 25;
  late int _remainingSeconds;
  Timer? _timer;
  bool _isRunning = false;


  // متغير للتحكم بمفتاح التبديل العلوي (كما في التصميم)
  bool _isFocusTimerTab = true;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _selectedMinutes * 60;
  }

  void _startTimer() {
    if (_timer != null) _timer!.cancel();
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _timer!.cancel();
          _isRunning = false;
        }
      });
    });
  }

  void _pauseTimer() {
    if (_timer != null) _timer!.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    if (_timer != null) _timer!.cancel();
    setState(() {
      _remainingSeconds = _selectedMinutes * 60;
      _isRunning = false;
    });
  }

  String get timerText {
    int hours = _remainingSeconds ~/ 3600;
    int minutes = (_remainingSeconds % 3600) ~/ 60;
    int seconds = _remainingSeconds % 60;
    if (hours > 0) return '${hours.toString()}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // حساب نسبة التقدم لرسم الدائرة المتحركة
  double get progress => _remainingSeconds / (_selectedMinutes * 60);

  @override
  void dispose() {
    if (_timer != null) _timer!.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QalamColors.teal, // الخلفية الزيتية
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),

            // 1. مفتاح التبديل العلوي (Study Room / Focus Timer) كما في التصميم
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              height: 55,
              decoration: BoxDecoration(
                color: QalamColors.cream.withOpacity(0.8), // خلفية شبه شفافة للمفتاح بالكامل
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isFocusTimerTab = false),
                      child: Container(
                        decoration: BoxDecoration(
                          color: !_isFocusTimerTab ? QalamColors.cream : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Study Room',
                          style: TextStyle(
                            color: !_isFocusTimerTab ? QalamColors.teal : QalamColors.teal.withOpacity(0.6),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isFocusTimerTab = true),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _isFocusTimerTab ? QalamColors.cream : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Focus Timer',
                          style: TextStyle(
                            color: _isFocusTimerTab ? QalamColors.teal : QalamColors.teal.withOpacity(0.6),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // 2. دائرة المؤقت مع حلقة التقدم
            Stack(
              alignment: Alignment.center,
              children: [
                // الدائرة الخلفية بلون الرمل الفاتح
                SizedBox(
                  width: 280,
                  height: 280,
                  child: CircularProgressIndicator(
                    value: 1.0,
                    strokeWidth: 12,
                    valueColor: AlwaysStoppedAnimation<Color>(QalamColors.cream.withOpacity(0.3)),
                  ),
                ),
                // الدائرة المتحركة (تتناقص مع الوقت)
                SizedBox(
                  width: 280,
                  height: 280,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 12,
                    backgroundColor: Colors.transparent,
                    valueColor: const AlwaysStoppedAnimation<Color>(QalamColors.cream),
                  ),
                ),
                // المحتوى الداخلي للدائرة
                Container(
                  width: 250,
                  height: 250,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: QalamColors.cream, // لون كريمي صافي من الداخل
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        timerText,
                        style: const TextStyle(
                          fontSize: 60,
                          fontWeight: FontWeight.bold,
                          color: QalamColors.teal,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Icon(Icons.science_outlined, color: QalamColors.teal, size: 30),
                      const SizedBox(height: 5),
                      const Text(
                        'STAGE: CELL',
                        style: TextStyle(
                          color: QalamColors.teal,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const Spacer(),

            // 3. زر البدء / الإيقاف متطابق مع التصميم المستطيل المنحني
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: _isRunning ? _pauseTimer : _startTimer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: QalamColors.sand, // اللون الرملي
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow, color: QalamColors.teal, size: 28),
                  label: Text(
                    _isRunning ? 'Pause Focus' : 'Start Focus',
                    style: const TextStyle(fontSize: 20, color: QalamColors.teal, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),

            // خيار إعادة الضبط واختيار الوقت
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: _resetTimer,
                  child: const Text('إعادة الضبط', style: TextStyle(color: QalamColors.cream, decoration: TextDecoration.underline)),
                ),
                const Text('|', style: TextStyle(color: QalamColors.cream)),
                DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    dropdownColor: QalamColors.teal,
                    icon: const Icon(Icons.arrow_drop_down, color: QalamColors.cream),
                    style: const TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold),
                    value: _selectedMinutes,
                    items: timeOptions.map((int val) => DropdownMenuItem<int>(
                        value: val,
                        child: Text(val >= 60 ? '${val ~/ 60} ساعة' : '$val دقيقة')
                    )).toList(),
                    onChanged: _isRunning ? null : (val) {
                      setState(() {
                        _selectedMinutes = val!;
                        _remainingSeconds = _selectedMinutes * 60;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}