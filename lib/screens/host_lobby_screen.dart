import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HostLobbyScreen extends StatefulWidget {
  const HostLobbyScreen({super.key});

  @override
  State<HostLobbyScreen> createState() => _HostLobbyScreenState();
}

class _HostLobbyScreenState extends State<HostLobbyScreen> {
  final _supabase = Supabase.instance.client;
  String _pinCode = '';
  String? _roomId; // تم تعديل النوع إلى String لدعم الـ UUID
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _createNewRoom();
  }

  Future<void> _createNewRoom() async {
    try {
      final random = Random();
      final pin = (10000 + random.nextInt(90000)).toString();

      final response = await _supabase.from('competition_rooms').insert({
        'pin_code': pin,
        'status': 'waiting',
      }).select().single();

      setState(() {
        _pinCode = pin;
        _roomId = response['id'].toString();
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ أثناء إنشاء الغرفة: $e')),
        );
      }
    }
  }

  Future<void> _startCompetition() async {
    if (_roomId == null) return;
    try {
      await _supabase
          .from('competition_rooms')
          .update({'status': 'active'})
          .eq('id', _roomId!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('انطلقت المسابقة! يتم الآن عرض الأسئلة...')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في بدء المسابقة: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E5654),
      appBar: AppBar(
        title: const Text('غرفة الانتظار', style: TextStyle(color: Color(0xFF1E5654), fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFDCCDB7),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCCDB7)))
          : Column(
        children: [
          const SizedBox(height: 40),
          const Text('انضموا الآن عبر الرمز:', style: TextStyle(fontSize: 24, color: Colors.white)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Text(
              _pinCode,
              style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold, letterSpacing: 10, color: Color(0xFF1E5654)),
            ),
          ),
          const SizedBox(height: 40),
          const Text('الطلاب المنضمون:', style: TextStyle(fontSize: 20, color: Color(0xFFDCCDB7))),
          const SizedBox(height: 10),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _supabase
                  .from('room_participants')
                  .stream(primaryKey: ['id'])
                  .eq('room_id', _roomId!),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFFDCCDB7)));
                final participants = snapshot.data!;
                if (participants.isEmpty) {
                  return const Center(child: Text('بانتظار دخول الطلاب...', style: TextStyle(color: Colors.white70, fontSize: 18)));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: participants.length,
                  itemBuilder: (context, index) {
                    return Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCCDB7).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFDCCDB7)),
                      ),
                      child: Text(
                        participants[index]['student_name'] ?? '',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDCCDB7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: _startCompetition,
                child: const Text('بدء المسابقة الآن', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E5654))),
              ),
            ),
          ),
        ],
      ),
    );
  }
}