import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'focus_timer_screen.dart';


class WaitingRoomScreen extends StatefulWidget {
  final bool isHost;
  final int durationMinutes;
  final String roomCode;

  const WaitingRoomScreen({
    Key? key,
    required this.isHost,
    required this.durationMinutes,
    required this.roomCode,
  }) : super(key: key);

  @override
  State<WaitingRoomScreen> createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends State<WaitingRoomScreen> {
  // محاكاة لحالة انضمام الطرف الآخر
  bool _isGuestJoined = false;

  @override
  void initState() {
    super.initState();
    // هنا مستقبلاً سنضع كود الاستماع لقاعدة البيانات (Supabase Realtime)
    // لمحاكاة انضمام الضيف بعد 3 ثوانٍ للتجربة
    if (widget.isHost) {
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _isGuestJoined = true;
          });
        }
      });
    }
  }

  void _copyRoomLink() {
    final link = 'https://qalamtime.vercel.app/join/${widget.roomCode}';
    Clipboard.setData(ClipboardData(text: link));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم نسخ رابط الغرفة، يمكنك إرساله الآن.'),
        backgroundColor: Color(0xFF1F497D),
      ),
    );
  }

  void _startSession() {
    // هذه الدالة ينفذها المضيف فقط لبدء الجلسة
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => FocusTimerScreen(durationMinutes: widget.durationMinutes),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: const Text('غرفة الانتظار', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: const Color(0xFF1F497D),
          elevation: 0,
          centerTitle: true,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.sync, size: 60, color: Color(0xFF1F497D)),
                const SizedBox(height: 20),

                Text(
                  widget.isHost ? 'أنت تدير هذه الجلسة' : 'في انتظار المضيف لبدء الجلسة...',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F497D),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'مدة الجلسة المحددة: ${widget.durationMinutes} دقيقة',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.black54),
                ),

                const SizedBox(height: 40),

                if (widget.isHost) ...[
                  Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Text(
                            'رابط الدعوة',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'qalamtime.vercel.app/join/${widget.roomCode}',
                                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                                    textDirection: TextDirection.ltr,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              IconButton(
                                onPressed: _copyRoomLink,
                                icon: const Icon(Icons.copy, color: Color(0xFF1F497D)),
                              )
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // حالة الطرف الآخر
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: _isGuestJoined ? Colors.green : Colors.orange),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _isGuestJoined ? Icons.check_circle : Icons.hourglass_empty,
                          color: _isGuestJoined ? Colors.green : Colors.orange,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _isGuestJoined ? 'الطرف الآخر متصل ومستعد' : 'في انتظار انضمام الطرف الآخر...',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _isGuestJoined ? Colors.green : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),

                  SizedBox(
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isGuestJoined ? const Color(0xFF1F497D) : Colors.grey,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: _isGuestJoined ? _startSession : null,
                      child: const Text(
                        'بدء الجلسة الآن',
                        style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ] else ...[
                  // واجهة الضيف
                  const Spacer(),
                  const Center(
                    child: CircularProgressIndicator(color: Color(0xFF1F497D)),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'ستبدأ الجلسة تلقائياً عندما يضغط المضيف على بدء.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                  const Spacer(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}