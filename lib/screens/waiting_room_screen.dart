import 'package:flutter/material.dart';
import '../theme/qalam_colors.dart';
// import 'quiz_screen.dart'; // سيتم تفعيل هذا للانتقال للمسابقة فور بدئها

class WaitingRoomScreen extends StatefulWidget {
  final String pinCode;
  final String studentName;

  const WaitingRoomScreen({
    super.key,
    required this.pinCode,
    required this.studentName,
  });

  @override
  State<WaitingRoomScreen> createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends State<WaitingRoomScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    // إعداد حركة (نبض) بسيطة لزر الانتظار ليعطي شعوراً بالحيوية
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // ملاحظة: هنا سيتم لاحقاً إضافة دالة الاستماع لقاعدة البيانات (Supabase)
    // بمجرد أن يتحول حالة الغرفة إلى 'active'، سيتم توجيه الطالب تلقائياً.
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr, // لغة الواجهة لتتطابق مع الـ QALAM-Q
      child: Scaffold(
        backgroundColor: QalamColors.teal,
        appBar: AppBar(
          backgroundColor: QalamColors.teal,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.exit_to_app, color: QalamColors.cream),
            onPressed: () => Navigator.pop(context), // الخروج من الغرفة
          ),
          title: const Column(
            children: [
              Text('QALAM-Q', style: TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold, fontSize: 18)),
              Text('Waiting Room', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // كرت معلومات الطالب والغرفة
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: QalamColors.cream,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: QalamColors.sand, width: 2),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.person, size: 50, color: QalamColors.teal),
                      const SizedBox(height: 10),
                      Text(
                        widget.studentName,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: QalamColors.teal),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'PIN: ${widget.pinCode}',
                        style: TextStyle(fontSize: 16, color: QalamColors.teal.withOpacity(0.7), fontWeight: FontWeight.bold, letterSpacing: 2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 50),

                // دائرة النبض (Pulsing Circle) للانتظار
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _pulseAnimation.value,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: QalamColors.sand.withOpacity(0.2),
                          border: Border.all(color: QalamColors.sand, width: 2),
                        ),
                        child: const Center(
                          child: Icon(Icons.access_time_filled, size: 50, color: QalamColors.sand),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 40),

                // نصوص الانتظار
                const Text(
                  'Waiting for host...',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: QalamColors.cream),
                ),
                const SizedBox(height: 10),
                const Text(
                  'The competition will start automatically as soon as the host hits play.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.white70, height: 1.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}