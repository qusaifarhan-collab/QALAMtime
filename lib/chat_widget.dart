import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'private_chat_screen.dart'; // استيراد شاشة المحادثة الخاصة

class ChatWidget extends StatelessWidget {
  final String currentUser;

  const ChatWidget({Key? key, required this.currentUser}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // قائمة افتراضية لأصدقائك (مستقبلاً سيتم جلبها من جدول المستخدمين في السيرفر)
    final List<Map<String, String>> friendsList = [
      {'id': 'user_A', 'name': '👩‍⚕️ د. لمياء', 'status': 'نشط الآن'},
      {'id': 'user_B', 'name': '👨‍⚕️ د. محمد', 'status': 'في جلسة تركيز'},
      {'id': 'user_C', 'name': 'أحمد عبدالله', 'status': 'غير متصل'},
    ];

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          // رأس القائمة (Header)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFF1F497D),
              borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_alt, color: Colors.white),
                SizedBox(width: 8),
                Text('قائمة الأصدقاء', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),

          // عرض الأصدقاء
          Expanded(
            child: ListView.separated(
              itemCount: friendsList.length,
              separatorBuilder: (context, index) => Divider(color: Colors.grey[200], height: 1),
              itemBuilder: (context, index) {
                final friend = friendsList[index];

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF1F497D).withOpacity(0.1),
                    child: Text(
                      friend['name']!.replaceAll(RegExp(r'[^أ-ي]'), '').substring(0, 1),
                      style: const TextStyle(color: Color(0xFF1F497D), fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(friend['name']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  subtitle: Text(
                    friend['status']!,
                    style: TextStyle(
                      color: friend['status'] == 'نشط الآن' ? Colors.green : Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  trailing: const Icon(Icons.chat_bubble_outline, color: Color(0xFF1F497D), size: 20),
                  onTap: () {
                    // عند الضغط على اسم الصديق، ننتقل فوراً لشاشة المحادثة الخاصة به
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PrivateChatScreen(
                          friendId: friend['id']!,
                          friendName: friend['name']!,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}