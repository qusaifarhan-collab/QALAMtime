import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/quiz_screen.dart';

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

        if (response != null && response['status'] == 'active') {
          _pollingTimer?.cancel();

          if (mounted) {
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
        }
      } catch (e) {
        // تجاهل أخطاء الشبكة اللحظية لضمان استمرار المحاولة
      }
    });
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
                  const Text(
                    'QALAM-Q',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE9E5D9),
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Waiting Room',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFFDCCDB7),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // بطاقة بيانات الطالب والرمز
                  Container(
                    width: 170,
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9E5D9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.person, size: 48, color: Color(0xFF145A5C)),
                        const SizedBox(height: 12),
                        Text(
                          widget.studentName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF145A5C),
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'PIN: ${widget.pinCode}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF145A5C),
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // أيقونة الساعة
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFDCCDB7), width: 3),
                    ),
                    child: const Center(
                      child: Icon(Icons.access_time_filled, size: 44, color: Color(0xFFDCCDB7)),
                    ),
                  ),
                  const SizedBox(height: 40),

                  const Text(
                    'Waiting for host...',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE9E5D9),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'The competition will start automatically as soon as the host hits play.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFFDCCDB7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}