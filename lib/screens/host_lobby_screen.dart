import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HostLobbyScreen extends StatefulWidget {
  final int roomId; // المعرف الحقيقي للغرفة في قاعدة البيانات
  final String pinCode;

  const HostLobbyScreen({super.key, required this.roomId, required this.pinCode});

  @override
  State<HostLobbyScreen> createState() => _HostLobbyScreenState();
}

class _HostLobbyScreenState extends State<HostLobbyScreen> {
  final _supabase = Supabase.instance.client;
  bool _isStarting = false;

  // دالة تغيير حالة الغرفة إلى active لتبدأ المسابقة عند جميع الطلاب
  Future<void> _startQuiz() async {
    setState(() => _isStarting = true);
    try {
      await _supabase
          .from('live_sessions')
          .update({'status': 'active'})
          .eq('id', widget.roomId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إطلاق المسابقة بنجاح!'), backgroundColor: Colors.green),
        );
        // هنا يمكنك لاحقاً نقل المشرف لشاشة مراقبة نتائج الطلاب (Leaderboard Dashboard)
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isStarting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF145A5C),
      appBar: AppBar(
        title: Text('غرفة الانتظار (PIN: ${widget.pinCode})', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // جلب أسماء الطلاب لحظياً (Real-time)
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                // نستمع لجدول المشاركين الخاص بهذه الغرفة فقط
                stream: _supabase
                    .from('room_participants')
                    .stream(primaryKey: ['id'])
                    .eq('room_id', widget.roomId),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('حدث خطأ في جلب البيانات', style: TextStyle(color: Colors.red)));
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFFDCCDB7)));
                  }

                  final participants = snapshot.data!;

                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: const Color(0xFFE9E5D9), borderRadius: BorderRadius.circular(15)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.people_alt, color: Color(0xFF145A5C), size: 30),
                            const SizedBox(width: 15),
                            Text(
                              'الطلاب المنضمون: ${participants.length}',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF145A5C)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: participants.isEmpty
                            ? const Center(child: Text('في انتظار انضمام الطلاب...', style: TextStyle(color: Color(0xFFE9E5D9), fontSize: 18)))
                            : ListView.builder(
                          itemCount: participants.length,
                          itemBuilder: (context, index) {
                            final studentName = participants[index]['student_name'] ?? 'طالب مجهول';
                            return Card(
                              color: const Color(0xFFDCCDB7),
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                leading: const CircleAvatar(backgroundColor: Color(0xFF145A5C), child: Icon(Icons.person, color: Colors.white)),
                                title: Text(studentName, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF145A5C))),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            // زر إطلاق المسابقة
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDCCDB7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: _isStarting ? null : _startQuiz,
                icon: _isStarting
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Color(0xFF145A5C)))
                    : const Icon(Icons.rocket_launch, color: Color(0xFF145A5C), size: 28),
                label: const Text('بدء المسابقة للجميع', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF145A5C))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}