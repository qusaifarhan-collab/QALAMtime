import 'dart:async';
import 'package:flutter/material.dart';

class FocusTimerScreen extends StatefulWidget {
  final int durationMinutes;

  const FocusTimerScreen({Key? key, required this.durationMinutes}) : super(key: key);

  @override
  State<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends State<FocusTimerScreen> with SingleTickerProviderStateMixin {
  late int _remainingSeconds;
  Timer? _timer;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.durationMinutes * 60;
    _startTimer();

    // تأثير نبض هندسي هادئ ورسمي
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _timer?.cancel();
        _sessionCompleted();
      }
    });
  }

  void _sessionCompleted() {
    _pulseController.stop();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          title: const Text('اكتملت الجلسة', style: TextStyle(color: Color(0xFF1F497D), fontWeight: FontWeight.bold)),
          content: const Text('عمل ممتاز. تم تسجيل الجلسة بنجاح.', style: TextStyle(color: Colors.black87)),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1F497D)),
              onPressed: () {
                Navigator.pop(context); // إغلاق النافذة
                Navigator.pop(context); // العودة
              },
              child: const Text('العودة للرئيسية', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _abortSession() {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          title: const Text('إلغاء الجلسة', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          content: const Text('إذا انسحبت الآن سيتم إلغاء الجلسة ولن يتم احتساب الوقت. هل أنت متأكد؟', style: TextStyle(color: Colors.black87)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('مواصلة الجلسة', style: TextStyle(color: Color(0xFF1F497D), fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                _timer?.cancel();
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('تأكيد الإلغاء', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  String get _formattedTime {
    int minutes = _remainingSeconds ~/ 60;
    int seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey[50], // خلفية متطابقة مع الموقع
        body: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              const Text(
                'جلسة تركيز مشتركة',
                style: TextStyle(color: Color(0xFF1F497D), fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 60),

              // الدائرة النابضة النظيفة (بدون إيموجي)
              Center(
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Container(
                      width: 200 + (_pulseController.value * 30),
                      height: 200 + (_pulseController.value * 30),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(color: const Color(0xFF1F497D).withOpacity(0.3), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF1F497D).withOpacity(0.1 + (_pulseController.value * 0.15)),
                            blurRadius: 30,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.lens_blur, // أيقونة هندسية مجردة
                          size: 80,
                          color: Color(0xFF1F497D),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 60),

              Text(
                _formattedTime,
                style: const TextStyle(
                  color: Color(0xFF1F497D),
                  fontSize: 70,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace',
                ),
              ),

              const Spacer(),

              Padding(
                padding: const EdgeInsets.only(bottom: 40.0),
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: _abortSession,
                  icon: const Icon(Icons.close),
                  label: const Text('إنهاء الجلسة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}