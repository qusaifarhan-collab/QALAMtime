import 'package:flutter/material.dart';
import 'screens/focus_timer_screen.dart';
import 'waiting_room_screen.dart';

class CreateRoomScreen extends StatefulWidget {
  const CreateRoomScreen({Key? key}) : super(key: key);

  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  int _selectedMinutes = 25;
  String? _selectedFriendId;

  // هذه القائمة حالياً كمثال واقعي لبيئتك.
  // في الخطوة القادمة، سنجعل التطبيق يجلب هذه البيانات تلقائياً من Supabase (الأصدقاء المضافين فقط).
  final List<Map<String, String>> _friendsList = [
    {'id': 'user_A', 'name': '👩‍⚕️ د. لمياء', 'status': 'صديق مضاف'},
    {'id': 'user_B', 'name': '👨‍⚕️ د. قصي', 'status': 'أنت'},
  ];

  void _sendInAppInvitation() {
    if (_selectedFriendId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء اختيار صديق من القائمة لإرسال الدعوة', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final friendName = _friendsList.firstWhere((f) => f['id'] == _selectedFriendId)['name'];

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم إرسال دعوة مذاكرة إلى $friendName بنجاح!'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => WaitingRoomScreen(
          isHost: true,
          durationMinutes: _selectedMinutes,
          roomCode: 'X7K9P', // رمز عشوائي مؤقت للتجربة
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // استخدمنا Directionality لضمان أن الواجهة تدعم اللغة العربية من اليمين لليسار بشكل مثالي
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey[50], // نفس لون خلفية الموقع تماماً
        appBar: AppBar(
          title: const Text('غرفة المذاكرة المشتركة', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: const Color(0xFF1F497D), // لون الهوية الأساسي
          elevation: 0,
          centerTitle: true,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '1. حدد فترة المذاكرة والتركيز:',
                  style: TextStyle(color: Color(0xFF1F497D), fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),

                // تصميم العداد بشكل بطاقة نظيفة بدون خطوط عشوائية
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle, color: Color(0xFF1F497D), size: 40),
                          onPressed: () {
                            if (_selectedMinutes > 5) {
                              setState(() => _selectedMinutes -= 5);
                            }
                          },
                        ),
                        const SizedBox(width: 25),
                        Text(
                          '$_selectedMinutes:00',
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 44,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 25),
                        IconButton(
                          icon: const Icon(Icons.add_circle, color: Color(0xFF1F497D), size: 40),
                          onPressed: () {
                            if (_selectedMinutes < 180) {
                              setState(() => _selectedMinutes += 5);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                const Text(
                  '2. اختر صديقاً (من قائمة أصدقائك):',
                  style: TextStyle(color: Color(0xFF1F497D), fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),

                Expanded(
                  child: ListView.builder(
                    itemCount: _friendsList.length,
                    itemBuilder: (context, index) {
                      final friend = _friendsList[index];
                      final isSelected = _selectedFriendId == friend['id'];

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedFriendId = friend['id'];
                          });
                        },
                        child: Card(
                          elevation: isSelected ? 4 : 1,
                          color: isSelected ? Colors.blue[50] : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isSelected ? const Color(0xFF1F497D) : Colors.transparent,
                              width: 2, // حواف صلبة نظيفة عند الاختيار فقط
                            ),
                          ),
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(15),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: const Color(0xFF1F497D),
                                  child: Text(
                                    // أخذ أول حرف من الاسم برمجياً
                                    friend['name']!.replaceAll(RegExp(r'[^أ-ي]'), '').isNotEmpty
                                        ? friend['name']!.replaceAll(RegExp(r'[^أ-ي]'), '').substring(0, 1)
                                        : 'ص',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        friend['name']!,
                                        style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        friend['status']!,
                                        style: const TextStyle(color: Colors.grey, fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(Icons.check_circle, color: Color(0xFF1F497D))
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1F497D),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 3,
                    ),
                    onPressed: _sendInAppInvitation,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.send, color: Colors.white),
                        SizedBox(width: 10),
                        Text(
                          'إرسال دعوة المذاكرة',
                          style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}