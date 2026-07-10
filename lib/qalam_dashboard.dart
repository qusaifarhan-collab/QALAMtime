import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class QalamDashboard extends StatefulWidget {
  const QalamDashboard({Key? key}) : super(key: key);

  @override
  State<QalamDashboard> createState() => _QalamDashboardState();
}

class _QalamDashboardState extends State<QalamDashboard> {
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();

  // متغيرات حالة المهام (لتجنب أخطاء الـ Checkbox)
  bool isUworldChecked = true;
  bool isReviewChecked = false;
  bool isCardioChecked = false;

  // متغير حالة خيارات بنك الأسئلة
  int selectedQBankOption = 0;

  Stream<List<Map<String, dynamic>>>? _chatStream;

  @override
  void initState() {
    super.initState();
    // حماية الاتصال بقاعدة البيانات لتجنب أي خطأ انهيار (Crash)
    try {
      _chatStream = Supabase.instance.client
          .from('private_messages')
          .stream(primaryKey: ['id'])
          .order('created_at', ascending: true);
    } catch (e) {
      debugPrint('Supabase Stream Error: $e');
      _chatStream = null;
    }
  }

  // استدعاء آمن لمعرف المستخدم
  String? get myUserId {
    try {
      return Supabase.instance.client.auth.currentUser?.id;
    } catch (e) {
      return null;
    }
  }

  final String drLamiaId = '00000000-0000-0000-0000-000000000000';

  @override
  Widget build(BuildContext context) {
    // تحديد عرض الشاشة لتعمل بكفاءة على الويب والجوال
    final isWeb = MediaQuery.of(context).size.width > 900;

    return Directionality(
      textDirection: TextDirection.ltr, // ليتطابق تماماً مع الصورة المرفقة
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F3F5),
        appBar: AppBar(
          title: const Text(
            'QALAMtime Research',
            style: TextStyle(color: Color(0xFF1F497D), fontWeight: FontWeight.bold, fontSize: 18),
          ),
          backgroundColor: Colors.white,
          elevation: 0.5,
          leading: IconButton(icon: const Icon(Icons.menu, color: Color(0xFF1F497D)), onPressed: () {}),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CircleAvatar(
                backgroundColor: Colors.grey[200],
                radius: 16,
                child: const Icon(Icons.person_outline, color: Color(0xFF1F497D), size: 18),
              ),
            )
          ],
        ),
        body: isWeb ? _buildWebLayout() : _buildMobileLayout(),
      ),
    );
  }

  // ================= تخطيط شاشة الكمبيوتر (الويب) =================
  Widget _buildWebLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch, // يمنع أخطاء الأبعاد اللانهائية
      children: [
        // 1. مؤقت التركيز وبنك الأسئلة (أقصى اليسار)
        Expanded(
          flex: 22,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildFocusTimer(),
                const SizedBox(height: 16),
                _buildQuestionBankWidget(),
              ],
            ),
          ),
        ),

        // 2. جدول المهام (الوسط)
        Expanded(
          flex: 38,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: _buildScheduleSection(),
          ),
        ),

        // 3. المحادثة والملف الشخصي (يمين الوسط)
        Expanded(
          flex: 25,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildDoctorProfileCard(),
                const SizedBox(height: 16),
                Expanded(child: _buildChatWidget()),
              ],
            ),
          ),
        ),

        // 4. القائمة الجانبية (أقصى اليمين لتطابق الصورة)
        _buildSidebar(),
      ],
    );
  }

  // ================= تخطيط شاشة الجوال =================
  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildDoctorProfileCard(),
          const SizedBox(height: 16),
          // تحديد طول للمحادثة في الجوال لتجنب الأخطاء
          SizedBox(height: 450, child: _buildChatWidget()),
          const SizedBox(height: 24),
          _buildScheduleSection(),
          const SizedBox(height: 24),
          _buildFocusTimer(),
          const SizedBox(height: 16),
          _buildQuestionBankWidget(),
        ],
      ),
    );
  }

  // ================= عناصر الواجهة الدقيقة =================

  Widget _buildSidebar() {
    return Container(
      width: 220,
      // تم نقل اللون والإطار إلى داخل BoxDecoration لتجنب الخطأ
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(left: BorderSide(color: Color(0xFFE0E0E0))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          _sidebarItem(Icons.dashboard, 'Dashboard', isActive: true),
          _sidebarItem(Icons.inventory_2_outlined, 'Question Bank'),
          _sidebarItem(Icons.timer_outlined, 'Focus Timer'),
          _sidebarItem(Icons.chat_bubble_outline, 'Academic Chat'),
          _sidebarItem(Icons.settings_outlined, 'Settings'),
        ],
      ),
    );
  }

  Widget _sidebarItem(IconData icon, String title, {bool isActive = false}) {
    return Container(
      color: isActive ? const Color(0xFF1F497D).withOpacity(0.05) : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: isActive ? const Color(0xFF1F497D) : Colors.grey.shade600, size: 20),
          const SizedBox(width: 16),
          Text(
            title,
            style: TextStyle(
              color: isActive ? const Color(0xFF1F497D) : Colors.grey.shade800,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFocusTimer() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        children: [
          Text('SOLO FOCUS', style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
          const SizedBox(height: 16),
          const Text('25:00', style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Color(0xFF1F497D))),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.play_arrow, color: Color(0xFF1F497D), size: 20),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.stop, color: Colors.grey, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.volume_up_outlined, size: 18, color: Colors.grey.shade500),
              const SizedBox(width: 24),
              Icon(Icons.headphones_outlined, size: 18, color: Colors.grey.shade500),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildQuestionBankWidget() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.description_outlined, size: 16, color: Color(0xFF1F497D)),
                  SizedBox(width: 8),
                  Text('Active QBank', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1F497D), fontSize: 13)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: Colors.grey.shade100,
                child: Text('ID: 84920', style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
              )
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'A 54-year-old male presents with worsening exertional dyspnea and orthopnea over the past month. Physical examination reveals an S3 gallop and a laterally displaced point of maximal impulse. Echocardiography shows an ejection fraction of 35%...',
            style: TextStyle(fontSize: 12, height: 1.5, color: Colors.black87),
            textAlign: TextAlign.justify,
          ),
          const SizedBox(height: 20),
          _buildQuestionOption('A) Administer Furosemide', 1),
          _buildQuestionOption('B) Initiate Beta-blocker therapy', 2),
          _buildQuestionOption('C) Order a cardiac consult', 3),
        ],
      ),
    );
  }

  Widget _buildQuestionOption(String text, int value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.grey.shade200)),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: Radio<int>(
              value: value,
              groupValue: selectedQBankOption,
              activeColor: const Color(0xFF1F497D),
              onChanged: (int? newValue) {
                if (newValue != null) setState(() => selectedQBankOption = newValue);
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: Colors.black87))),
        ],
      ),
    );
  }

  Widget _buildScheduleSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Schedule & Progress', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F497D))),
                  const SizedBox(height: 4),
                  Text("Today's Academic Protocol", style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Completion 65%', style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: 120,
                    height: 6,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: const LinearProgressIndicator(value: 0.65, backgroundColor: Color(0xFFE9ECEF), valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1F497D))),
                    ),
                  )
                ],
              )
            ],
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(flex: 2, child: Text('Tags', style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.bold))),
                Expanded(flex: 3, child: Text('Time', style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.bold))),
                Expanded(flex: 4, child: Text('Task', style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.bold))),
                const SizedBox(width: 24), // مساحة للـ Checkbox
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildPeriodHeader('MORNING'),
          _buildTaskRow('STUDY', null, '06:00\n08:00', 'UWorld Block 1\n(Random)', isUworldChecked, (val) => setState(() => isUworldChecked = val ?? false)),
          _buildTaskRow('STUDY', null, '08:00\n10:00', 'Review Incorrects', isReviewChecked, (val) => setState(() => isReviewChecked = val ?? false)),
          const SizedBox(height: 16),
          _buildPeriodHeader('NOON'),
          _buildTaskRow('STUDY', 'SOLO', '12:00\n14:00', 'Cardiology\nPathoma', isCardioChecked, (val) => setState(() => isCardioChecked = val ?? false)),
        ],
      ),
    );
  }

  Widget _buildPeriodHeader(String title) {
    return Container(
      width: double.infinity,
      color: Colors.grey.shade50,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      margin: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade600, letterSpacing: 1), textAlign: TextAlign.right),
    );
  }

  Widget _buildTaskRow(String tag1, String? tag2, String time, String taskName, bool isChecked, ValueChanged<bool?> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(color: Colors.grey.shade100, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
                  child: Text(tag1, style: TextStyle(fontSize: 9, color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
                ),
                if (tag2 != null) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(color: Colors.grey.shade100, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
                    child: Text(tag2, style: TextStyle(fontSize: 9, color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
                  ),
                ]
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(time, style: TextStyle(fontSize: 11, color: Colors.grey.shade600, height: 1.5)),
          ),
          Expanded(
            flex: 4,
            child: Text(taskName, style: TextStyle(fontSize: 12, color: isChecked ? Colors.grey : const Color(0xFF1F497D), fontWeight: FontWeight.w600, height: 1.5, decoration: isChecked ? TextDecoration.lineThrough : null)),
          ),
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(value: isChecked, activeColor: const Color(0xFF1F497D), onChanged: onChanged),
          )
        ],
      ),
    );
  }

  Widget _buildDoctorProfileCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade200)),
      child: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(radius: 20, backgroundColor: Colors.grey.shade200, child: const Icon(Icons.person, color: Colors.grey)),
              Positioned(bottom: 0, right: 0, child: Container(width: 10, height: 10, decoration: BoxDecoration(color: Colors.green, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)))),
            ],
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Dr. Lamia', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1F497D))),
              Text('USMLE PREP', style: TextStyle(fontSize: 10, color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChatWidget() {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade100))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.lock_outline, size: 14, color: Color(0xFF1F497D)),
                    SizedBox(width: 8),
                    Text('Secure Chat', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1F497D), fontSize: 12)),
                  ],
                ),
                Icon(Icons.more_vert, size: 16, color: Colors.grey.shade500),
              ],
            ),
          ),
          Expanded(
            child: _chatStream == null
                ? Center(child: Text('Chat is offline', style: TextStyle(color: Colors.grey.shade400)))
                : StreamBuilder<List<Map<String, dynamic>>>(
              stream: _chatStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) return const Center(child: Text('Error loading chat'));
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(strokeWidth: 2));

                // فلترة الرسائل بأمان
                final data = snapshot.data!;
                final messages = data.where((msg) {
                  final sender = msg['sender_id']?.toString();
                  final receiver = msg['receiver_id']?.toString();
                  return (sender == myUserId && receiver == drLamiaId) || (sender == drLamiaId && receiver == myUserId);
                }).toList();

                if (messages.isEmpty) {
                  // محادثة تجريبية لتطابق الصورة
                  return _buildDummyChat();
                }

                return ListView.builder(
                  controller: _chatScrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg['sender_id'] == myUserId;
                    return _buildMessageBubble(msg['message_content'].toString(), isMe);
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 36,
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
                    child: TextField(
                      controller: _chatController,
                      style: const TextStyle(fontSize: 13),
                      decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () async {
                    if (_chatController.text.trim().isEmpty || myUserId == null) return;
                    final txt = _chatController.text.trim();
                    _chatController.clear();
                    try {
                      await Supabase.instance.client.from('private_messages').insert({
                        'sender_id': myUserId,
                        'receiver_id': drLamiaId,
                        'message_content': txt,
                      });
                    } catch (_) {}
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: const Color(0xFF1F497D), borderRadius: BorderRadius.circular(4)),
                    child: const Icon(Icons.send, color: Colors.white, size: 16),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  // المحادثة الافتراضية إذا كانت قاعدة البيانات فارغة لتطابق الصورة بالضبط
  Widget _buildDummyChat() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildMessageBubble("Are you ready for the\nblock 4 review?", false),
        _buildMessageBubble("Yes, I have completed the assigned\nreadings. Let's start.", true),
      ],
    );
  }

  Widget _buildMessageBubble(String text, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFF1F497D) : Colors.grey.shade100,
          border: isMe ? null : Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(text, style: TextStyle(color: isMe ? Colors.white : Colors.black87, fontSize: 12, height: 1.4), textAlign: isMe ? TextAlign.right : TextAlign.left),
            const SizedBox(height: 4),
            Text('AM 09:15', style: TextStyle(color: isMe ? Colors.white70 : Colors.grey, fontSize: 9)),
          ],
        ),
      ),
    );
  }
}