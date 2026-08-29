import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'quiz_screen.dart';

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

class _WaitingRoomScreenState extends State<WaitingRoomScreen> {
  final _supabase = Supabase.instance.client;
  Timer? _pollingTimer;
  String _debugMessage = "جاري الاتصال بالسيرفر..."; // لمعرفة ما يحدث خلف الكواليس

  @override
  void initState() {
    super.initState();
    _startPollingRoomStatus();
  }

  void _startPollingRoomStatus() {
    _pollingTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      try {
        final response = await _supabase
            .from('live_sessions')
            .select('status')
            .eq('pin', widget.pinCode)
            .maybeSingle();

        if (response != null) {
          if (mounted) {
            setState(() {
              _debugMessage = "حالة الغرفة في السيرفر الآن: ${response['status']}";
            });
          }

          if (response['status'] == 'active') {
            _pollingTimer?.cancel();
            _forceGoToQuiz(); // الانتقال التلقائي
          }
        } else {
          if (mounted) setState(() => _debugMessage = "الغرفة غير موجودة في السيرفر!");
        }
      } catch (e) {
        if (mounted) setState(() => _debugMessage = "خطأ في الاتصال: $e");
      }
    });
  }

  // دالة الانتقال المباشر
  void _forceGoToQuiz() {
    _pollingTimer?.cancel();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => QuizScreen(
          roomId: widget.pinCode,
          studentName: widget.studentName,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF145A5C),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 16,
              left: 16,
              child: IconButton(
                icon: const Icon(Icons.exit_to_app, color: Color(0xFFE9E5D9), size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('QALAM-Q', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFE9E5D9), letterSpacing: 1.5)),
                  const SizedBox(height: 4),
                  const Text('Waiting Room', style: TextStyle(fontSize: 14, color: Color(0xFFDCCDB7))),
                  const SizedBox(height: 40),

                  Container(
                    width: 170,
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    decoration: BoxDecoration(color: const Color(0xFFE9E5D9), borderRadius: BorderRadius.circular(20)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.person, size: 48, color: Color(0xFF145A5C)),
                        const SizedBox(height: 12),
                        Text(widget.studentName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF145A5C)), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 8),
                        Text('PIN: ${widget.pinCode}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF145A5C), letterSpacing: 1.2)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  const CircularProgressIndicator(color: Color(0xFFDCCDB7)),
                  const SizedBox(height: 30),

                  const Text('Waiting for host...', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFE9E5D9))),

                  const SizedBox(height: 20),
                  // نص يظهر لك أنت كمبرمج لمعرفة الخلل
                  Text(_debugMessage, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.orange)),

                  const SizedBox(height: 40),

                  // 🔥 زر الإجبار لكشف المشكلة
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15)
                    ),
                    onPressed: _forceGoToQuiz,
                    icon: const Icon(Icons.bug_report),
                    label: const Text("دخول إجباري للاختبار (للتجربة)", style: TextStyle(fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}