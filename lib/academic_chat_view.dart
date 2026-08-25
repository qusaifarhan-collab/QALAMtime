import 'package:flutter/material.dart';
import 'theme/qalam_colors.dart'; // استدعاء ملف الألوان الصحيح

class AcademicChatView extends StatefulWidget {
  const AcademicChatView({Key? key}) : super(key: key);
  @override
  State<AcademicChatView> createState() => _AcademicChatViewState();
}

class _AcademicChatViewState extends State<AcademicChatView> {
  final List<Map<String, dynamic>> _friends = [
    {'id': '1', 'name': 'د. أحمد (صديق)', 'lastMessage': 'متى سنبدأ جلسة التركيز؟', 'time': '10:30 ص'},
    {'id': '2', 'name': 'زميل دراسة', 'lastMessage': 'تم حل 40 سؤال من بنك الأسئلة', 'time': '09:15 ص'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: QalamColors.teal, // الخلفية الزيتية الأساسية
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 40.0, right: 20.0, left: 20.0, bottom: 20.0),
            child: Text(
                'المحادثات الأكاديمية',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: QalamColors.cream)
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _friends.length,
              itemBuilder: (context, index) {
                final friend = _friends[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: QalamColors.cream, // خلفية كريمية لكل محادثة
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: QalamColors.teal.withOpacity(0.1),
                      radius: 25,
                      child: const Icon(Icons.person, color: QalamColors.teal, size: 30),
                    ),
                    title: Text(
                        friend['name'],
                        style: const TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal, fontSize: 16)
                    ),
                    subtitle: Text(
                        friend['lastMessage'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: QalamColors.teal.withOpacity(0.7))
                    ),
                    trailing: Text(
                        friend['time'],
                        style: const TextStyle(color: QalamColors.teal, fontSize: 12, fontWeight: FontWeight.bold)
                    ),
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ChatRoomScreen(friendName: friend['name'], friendId: friend['id'])
                          )
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// شاشة غرفة المحادثة الفردية
// ============================================================================
class ChatRoomScreen extends StatefulWidget {
  final String friendName;
  final String friendId;
  const ChatRoomScreen({Key? key, required this.friendName, required this.friendId}) : super(key: key);
  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final TextEditingController _messageController = TextEditingController();

  final List<Map<String, dynamic>> _messages = [
    {'id': 'm1', 'senderId': '1', 'text': 'السلام عليكم، هل أنت جاهز للمذاكرة؟', 'isMe': false},
    {'id': 'm2', 'senderId': 'me', 'text': 'وعليكم السلام، نعم جاهز.', 'isMe': true},
  ];

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;
    setState(() {
      _messages.add({'id': DateTime.now().toString(), 'senderId': 'me', 'text': _messageController.text.trim(), 'isMe': true});
    });
    _messageController.clear();
  }

  void _blockUser() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: QalamColors.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('تأكيد الحظر', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
        content: Text('هل أنت متأكد أنك تريد حظر ${widget.friendName}؟', style: const TextStyle(color: QalamColors.teal)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: QalamColors.teal))),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حظر المستخدم.')));
            },
            child: const Text('حظر', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: QalamColors.teal, // خلفية الشات زيتية
        appBar: AppBar(
          backgroundColor: QalamColors.teal,
          elevation: 0,
          iconTheme: const IconThemeData(color: QalamColors.cream),
          title: Row(
            children: [
              CircleAvatar(
                backgroundColor: QalamColors.cream,
                radius: 18,
                child: const Icon(Icons.person, color: QalamColors.teal, size: 20),
              ),
              const SizedBox(width: 10),
              Text(widget.friendName, style: const TextStyle(color: QalamColors.cream, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: QalamColors.cream),
              color: QalamColors.cream,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onSelected: (val) { if (val == 'block') _blockUser(); },
              itemBuilder: (context) => [
                const PopupMenuItem(
                    value: 'block',
                    child: Row(children: [Icon(Icons.block, color: Colors.red, size: 20), SizedBox(width: 10), Text('حظر المستخدم', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))])
                ),
              ],
            )
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  bool isMe = msg['isMe'];

                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 15),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                      decoration: BoxDecoration(
                        color: isMe ? QalamColors.sand : QalamColors.cream, // الرملي لرسائلك، والكريمي لرسائل صديقك
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(20),
                          topRight: const Radius.circular(20),
                          bottomLeft: Radius.circular(isMe ? 20 : 0), // زاوية حادة لفقاعة المستلم
                          bottomRight: Radius.circular(isMe ? 0 : 20), // زاوية حادة لفقاعة المرسل
                        ),
                      ),
                      child: Text(
                          msg['text'],
                          style: const TextStyle(color: QalamColors.teal, fontSize: 16, fontWeight: FontWeight.w600),
                          textAlign: TextAlign.right
                      ),
                    ),
                  );
                },
              ),
            ),

            // منطقة إدخال النص
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              decoration: BoxDecoration(
                color: QalamColors.teal,
                border: Border(top: BorderSide(color: QalamColors.cream.withOpacity(0.2))),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(color: QalamColors.teal),
                        decoration: InputDecoration(
                            hintText: 'اكتب رسالتك هنا...',
                            hintStyle: TextStyle(color: QalamColors.teal.withOpacity(0.5)),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide.none
                            ),
                            filled: true,
                            fillColor: QalamColors.cream, // خلفية حقل الإدخال كريمية
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15)
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    CircleAvatar(
                        backgroundColor: QalamColors.sand,
                        radius: 25,
                        child: IconButton(
                            icon: const Icon(Icons.send, color: QalamColors.teal),
                            onPressed: _sendMessage
                        )
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}