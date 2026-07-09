import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PrivateChatScreen extends StatefulWidget {
  final String friendId;
  final String friendName;

  const PrivateChatScreen({
    Key? key,
    required this.friendId,
    required this.friendName,
  }) : super(key: key);

  @override
  State<PrivateChatScreen> createState() => _PrivateChatScreenState();
}

class _PrivateChatScreenState extends State<PrivateChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _selectedExpiry = '1_day';
  final Map<String, String> _expiryOptions = {
    '1_day': 'تختفي بعد يوم',
    '7_days': 'تختفي بعد أسبوع',
    '30_days': 'تختفي بعد شهر',
  };

  final myUserId = Supabase.instance.client.auth.currentUser?.id;

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || myUserId == null) return;

    final messageText = _messageController.text.trim();
    final expiryType = _selectedExpiry;

    DateTime expiryDate = DateTime.now();
    if (expiryType == '1_day') {
      expiryDate = expiryDate.add(const Duration(days: 1));
    } else if (expiryType == '7_days') {
      expiryDate = expiryDate.add(const Duration(days: 7));
    } else if (expiryType == '30_days') {
      expiryDate = expiryDate.add(const Duration(days: 30));
    }

    setState(() {
      _messageController.clear();
    });

    // سحب الشاشة للأسفل عند إرسال رسالة جديدة
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 100,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }

    try {
      await Supabase.instance.client.from('private_messages').insert({
        'sender_id': myUserId,
        'receiver_id': widget.friendId,
        'message_content': messageText,
        'expiry_type': expiryType,
        'expires_at': expiryDate.toIso8601String(),
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء الإرسال: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl, // تحديد الاتجاه من اليمين لليسار لدعم العربية بشكل صحيح
      child: Scaffold(
        backgroundColor: Colors.grey[100], // خلفية تشبه الواتساب
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.friendName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const Text('محادثة خاصة ومشفرة', style: TextStyle(fontSize: 12, color: Colors.white70)),
            ],
          ),
          backgroundColor: const Color(0xFF1F497D),
          elevation: 1,
        ),
        body: Column(
          children: [
            Expanded(
              child: myUserId == null
                  ? const Center(child: Text('الرجاء تسجيل الدخول أولاً'))
                  : StreamBuilder<List<Map<String, dynamic>>>(
                stream: Supabase.instance.client
                    .from('private_messages')
                    .stream(primaryKey: ['id'])
                    .order('created_at', ascending: true),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFF1F497D)));
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.security, size: 60, color: Colors.grey),
                          const SizedBox(height: 16),
                          Text(
                            'المحادثة مع ${widget.friendName} مشفرة.\nسيتم تدمير الرسائل تلقائياً لتوفير المساحة.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  }

                  final messages = snapshot.data!.where((msg) =>
                  (msg['sender_id'] == myUserId && msg['receiver_id'] == widget.friendId) ||
                      (msg['sender_id'] == widget.friendId && msg['receiver_id'] == myUserId)).toList();

                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      final isMe = msg['sender_id'] == myUserId;

                      // التصميم المشابه للواتساب/تيليجرام
                      return Align(
                        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75, // ألا تتجاوز الرسالة 75% من الشاشة
                          ),
                          decoration: BoxDecoration(
                            color: isMe ? const Color(0xFF1F497D) : Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(4),
                              bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(16),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 2,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Text(
                            msg['message_content'],
                            style: TextStyle(
                              color: isMe ? Colors.white : Colors.black87,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // شريط إدخال الرسالة
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.grey.withOpacity(0.1), spreadRadius: 1, blurRadius: 10, offset: const Offset(0, -1)),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.timer, size: 16, color: Color(0xFF1F497D)),
                        const SizedBox(width: 8),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedExpiry,
                            icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF1F497D)),
                            style: const TextStyle(color: Color(0xFF1F497D), fontSize: 13, fontWeight: FontWeight.bold),
                            onChanged: (String? newValue) {
                              if (newValue != null) {
                                setState(() => _selectedExpiry = newValue);
                              }
                            },
                            items: _expiryOptions.entries.map<DropdownMenuItem<String>>((entry) {
                              return DropdownMenuItem<String>(
                                value: entry.key,
                                child: Text(entry.value),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            decoration: InputDecoration(
                              hintText: 'اكتب رسالتك...',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(25),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: Colors.grey[200],
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            ),
                            onSubmitted: (_) => _sendMessage(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        CircleAvatar(
                          backgroundColor: const Color(0xFF1F497D),
                          radius: 22,
                          child: IconButton(
                            icon: const Icon(Icons.send, color: Colors.white, size: 20),
                            onPressed: _sendMessage,
                          ),
                        ),
                      ],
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