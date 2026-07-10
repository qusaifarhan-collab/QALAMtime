import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class QalamDashboard extends StatefulWidget {
  const QalamDashboard({Key? key}) : super(key: key);

  @override
  State<QalamDashboard> createState() => _QalamDashboardState();
}

class _QalamDashboardState extends State<QalamDashboard> {
  // === 1. متغيرات المحادثة ===
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();
  String _selectedExpiry = '1_day';
  final Map<String, String> _expiryOptions = {'1_day': 'يوم', '7_days': 'أسبوع', '30_days': 'شهر'};

  // === 2. متغيرات بنك الأسئلة والتقييم ===
  int selectedQBankOption = 0;
  bool hasAnswered = false;
  int correctOption = 1;
  String questionText = 'Loading active question...';
  String opt1 = 'Loading...'; String opt2 = 'Loading...'; String opt3 = 'Loading...';

  // === 3. متغيرات المهام الأكاديمية (الآن أصبحت ديناميكية) ===
  Map<String, bool> myTasks = {
    'uworld_1': false,
    'review_inc': false,
    'cardio_path': false,
  };

  // === 4. بيانات الملفات الشخصية ===
  String myName = 'جاري التحميل...';
  String drName = 'Loading...';
  String drBio = 'Loading...';

  // === 5. الاتصال بقاعدة البيانات ===
  final _supabase = Supabase.instance.client;
  String? get myUserId => _supabase.auth.currentUser?.id;
  final String drLamiaId = '00000000-0000-0000-0000-000000000000'; // تذكر تغييره للـ UUID الحقيقي لاحقاً

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  // === دالة جلب البيانات الحقيقية من Supabase ===
  Future<void> _fetchDashboardData() async {
    try {
      final currentId = myUserId;
      if (currentId != null) {
        // 1. جلب بياناتك أنت
        final myData = await _supabase.from('profiles').select('full_name').eq('id', currentId).maybeSingle();
        if (myData != null && mounted) setState(() => myName = myData['full_name'] ?? 'مستخدم المنصة');

        // 2. جلب حالة المهام الخاصة بك
        final tasksData = await _supabase.from('daily_tasks').select().eq('user_id', currentId);
        if (mounted) {
          setState(() {
            for (var row in tasksData) {
              final code = row['task_code'] as String;
              final isCompleted = row['is_completed'] as bool;
              if (myTasks.containsKey(code)) myTasks[code] = isCompleted;
            }
          });
        }
      }

      // 3. جلب بيانات الدكتورة
      final profileData = await _supabase.from('profiles').select().eq('id', drLamiaId).maybeSingle();
      if (profileData != null && mounted) {
        setState(() {
          drName = profileData['full_name'] ?? 'Dr. Lamia';
          drBio = profileData['academic_bio'] ?? 'USMLE PREP';
        });
      }

      // 4. جلب السؤال الأكاديمي
      final qData = await _supabase.from('academic_questions').select().limit(1).maybeSingle();
      if (qData != null && mounted) {
        setState(() {
          questionText = qData['question_text'];
          opt1 = qData['option_1']; opt2 = qData['option_2']; opt3 = qData['option_3'];
          correctOption = qData['correct_option'];
        });
      }
    } catch (e) {
      debugPrint('Error fetching data: $e');
    }
  }

  // === دالة تبديل حالة المهمة وحفظها في قاعدة البيانات فوراً ===
  Future<void> _toggleTask(String taskCode, bool isCompleted) async {
    final currentId = myUserId;
    if (currentId == null) return; // يجب أن يكون مسجلاً للدخول

    // 1. تحديث الشاشة فوراً لكي لا يشعر المستخدم ببطء
    setState(() {
      myTasks[taskCode] = isCompleted;
    });

    // 2. الحفظ في السيرفر بالخلفية
    try {
      await _supabase.from('daily_tasks').upsert({
        'user_id': currentId,
        'task_code': taskCode,
        'is_completed': isCompleted,
      });
    } catch (e) {
      debugPrint('Error updating task: $e');
      // إذا فشل الحفظ، نعيد الزر لحالته السابقة
      if (mounted) {
        setState(() => myTasks[taskCode] = !isCompleted);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('فشل حفظ المهمة، تأكد من الاتصال'), backgroundColor: Colors.red));
      }
    }
  }

  // === دالة إرسال الرسائل ===
  Future<void> _sendMessage() async {
    if (_chatController.text.trim().isEmpty || myUserId == null) return;
    final messageText = _chatController.text.trim();
    final expiryType = _selectedExpiry;

    DateTime expiryDate = DateTime.now();
    if (expiryType == '1_day') expiryDate = expiryDate.add(const Duration(days: 1));
    else if (expiryType == '7_days') expiryDate = expiryDate.add(const Duration(days: 7));
    else if (expiryType == '30_days') expiryDate = expiryDate.add(const Duration(days: 30));

    setState(() => _chatController.clear());

    if (_chatScrollController.hasClients) {
      _chatScrollController.animateTo(_chatScrollController.position.maxScrollExtent + 100, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }

    try {
      await _supabase.from('private_messages').insert({
        'sender_id': myUserId,
        'receiver_id': drLamiaId,
        'message_content': messageText,
        'expiry_type': expiryType,
        'expires_at': expiryDate.toIso8601String(),
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = MediaQuery.of(context).size.width > 900;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F3F5),
        appBar: AppBar(
          title: const Text('QALAMtime Research', style: TextStyle(color: Color(0xFF1F497D), fontWeight: FontWeight.bold, fontSize: 18)),
          backgroundColor: Colors.white, elevation: 0.5,
          leading: IconButton(icon: const Icon(Icons.menu, color: Color(0xFF1F497D)), onPressed: () {}),
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(myName, style: const TextStyle(color: Color(0xFF1F497D), fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CircleAvatar(
                backgroundColor: Colors.grey.shade200,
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

  Widget _buildWebLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 22, child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [_buildFocusTimer(), const SizedBox(height: 16), _buildQuestionBankWidget()]))),
        Expanded(flex: 38, child: SingleChildScrollView(padding: const EdgeInsets.symmetric(vertical: 16), child: _buildScheduleSection())),
        Expanded(flex: 25, child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [_buildDoctorProfileCard(), const SizedBox(height: 16), Expanded(child: _buildChatWidget())]))),
        _buildSidebar(),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildDoctorProfileCard(), const SizedBox(height: 16),
          SizedBox(height: 450, child: _buildChatWidget()), const SizedBox(height: 24),
          _buildScheduleSection(), const SizedBox(height: 24),
          _buildFocusTimer(), const SizedBox(height: 16),
          _buildQuestionBankWidget(),
        ],
      ),
    );
  }

  // ================= الأقسام الفرعية =================

  Widget _buildSidebar() {
    return Container(
      width: 220,
      decoration: const BoxDecoration(color: Colors.white, border: Border(left: BorderSide(color: Color(0xFFE0E0E0)))),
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
          Text(title, style: TextStyle(color: isActive ? const Color(0xFF1F497D) : Colors.grey.shade800, fontWeight: isActive ? FontWeight.bold : FontWeight.w500, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildFocusTimer() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0))),
      child: Column(
        children: [
          Text('SOLO FOCUS', style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
          const SizedBox(height: 16),
          const Text('25:00', style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Color(0xFF1F497D))),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE0E0E0)), borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.play_arrow, color: Color(0xFF1F497D), size: 20)),
              const SizedBox(width: 16),
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE0E0E0)), borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.stop, color: Colors.grey, size: 20)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionBankWidget() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: const [Icon(Icons.description_outlined, size: 16, color: Color(0xFF1F497D)), SizedBox(width: 8), Text('Active QBank', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1F497D), fontSize: 13))]),
              Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), color: Colors.grey.shade100, child: Text('ID: 84920', style: TextStyle(fontSize: 10, color: Colors.grey.shade500)))
            ],
          ),
          const SizedBox(height: 16),
          Text(questionText, style: const TextStyle(fontSize: 12, height: 1.5, color: Colors.black87), textAlign: TextAlign.justify),
          const SizedBox(height: 20),
          _buildQuestionOption(opt1, 1),
          _buildQuestionOption(opt2, 2),
          _buildQuestionOption(opt3, 3),
        ],
      ),
    );
  }

  Widget _buildQuestionOption(String text, int value) {
    Color bgColor = Colors.white;
    Color borderColor = const Color(0xFFE0E0E0);

    if (hasAnswered) {
      if (value == correctOption) {
        bgColor = Colors.green.shade50; borderColor = Colors.green;
      } else if (value == selectedQBankOption && value != correctOption) {
        bgColor = Colors.red.shade50; borderColor = Colors.red;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(6), border: Border.all(color: borderColor)),
      child: Row(
        children: [
          SizedBox(
            width: 20, height: 20,
            child: Radio<int>(
              value: value,
              groupValue: selectedQBankOption,
              activeColor: hasAnswered ? (value == correctOption ? Colors.green : Colors.red) : const Color(0xFF1F497D),
              onChanged: hasAnswered ? null : (int? newValue) {
                if (newValue != null) setState(() { selectedQBankOption = newValue; hasAnswered = true; });
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: Colors.black87))),
        ],
      ),
    );
  }

  // === قسم الجدول المحدث (يقرأ ويكتب من Map الحقيقية) ===
  Widget _buildScheduleSection() {
    // حساب الإنجاز بناءً على القيم الحقيقية من قاعدة البيانات
    int completedTasks = myTasks.values.where((isComplete) => isComplete).length;
    double progress = completedTasks / myTasks.length;

    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0))),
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
                  Text('Completion ${(progress * 100).toInt()}%', style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  SizedBox(width: 120, height: 6, child: ClipRRect(borderRadius: BorderRadius.circular(3), child: LinearProgressIndicator(value: progress, backgroundColor: const Color(0xFFE9ECEF), valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1F497D)))))
                ],
              )
            ],
          ),
          const SizedBox(height: 24),
          _buildPeriodHeader('MORNING'),
          _buildTaskRow('STUDY', null, '06:00\n08:00', 'UWorld Block 1\n(Random)', myTasks['uworld_1'] ?? false, (val) => _toggleTask('uworld_1', val ?? false)),
          _buildTaskRow('STUDY', null, '08:00\n10:00', 'Review Incorrects', myTasks['review_inc'] ?? false, (val) => _toggleTask('review_inc', val ?? false)),
          const SizedBox(height: 16),
          _buildPeriodHeader('NOON'),
          _buildTaskRow('STUDY', 'SOLO', '12:00\n14:00', 'Cardiology\nPathoma', myTasks['cardio_path'] ?? false, (val) => _toggleTask('cardio_path', val ?? false)),
        ],
      ),
    );
  }

  Widget _buildPeriodHeader(String title) {
    return Container(width: double.infinity, color: Colors.grey.shade50, padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16), margin: const EdgeInsets.only(bottom: 8), child: Text(title, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade600, letterSpacing: 1), textAlign: TextAlign.right));
  }

  Widget _buildTaskRow(String tag1, String? tag2, String time, String taskName, bool isChecked, ValueChanged<bool?> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: Text(time, style: TextStyle(fontSize: 11, color: Colors.grey.shade600, height: 1.5))),
          Expanded(flex: 4, child: Text(taskName, style: TextStyle(fontSize: 12, color: isChecked ? Colors.grey : const Color(0xFF1F497D), fontWeight: FontWeight.w600, height: 1.5, decoration: isChecked ? TextDecoration.lineThrough : null))),
          SizedBox(width: 24, height: 24, child: Checkbox(value: isChecked, activeColor: const Color(0xFF1F497D), onChanged: onChanged))
        ],
      ),
    );
  }

  Widget _buildDoctorProfileCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0))),
      child: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(radius: 20, backgroundColor: Colors.grey.shade200, child: const Icon(Icons.person, color: Colors.grey)),
              Positioned(bottom: 0, right: 0, child: Container(width: 10, height: 10, decoration: BoxDecoration(color: Colors.green, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)))),
            ],
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(drName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1F497D))), Text(drBio, style: TextStyle(fontSize: 10, color: Colors.grey.shade600, fontWeight: FontWeight.bold))]),
        ],
      ),
    );
  }

  Widget _buildChatWidget() {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0))),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFE0E0E0)))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: const [Icon(Icons.lock_outline, size: 14, color: Color(0xFF1F497D)), SizedBox(width: 8), Text('Secure Chat', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1F497D), fontSize: 12))]),
                Icon(Icons.more_vert, size: 16, color: Colors.grey.shade500),
              ],
            ),
          ),
          Expanded(
            child: myUserId == null
                ? const Center(child: Text('Please login first', style: TextStyle(color: Colors.grey)))
                : StreamBuilder<List<Map<String, dynamic>>>(
              stream: _supabase.from('private_messages').stream(primaryKey: ['id']).order('created_at', ascending: true),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No messages yet', style: TextStyle(color: Colors.grey)));

                final messages = snapshot.data!.where((msg) =>
                (msg['sender_id'] == myUserId && msg['receiver_id'] == drLamiaId) ||
                    (msg['sender_id'] == drLamiaId && msg['receiver_id'] == myUserId)).toList();

                return ListView.builder(
                  controller: _chatScrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg['sender_id'] == myUserId;
                    return _buildMessageBubble(msg['message_content'], isMe);
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.timer, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedExpiry,
                        icon: const Icon(Icons.arrow_drop_down, color: Colors.grey, size: 16),
                        style: const TextStyle(color: Colors.grey, fontSize: 11),
                        onChanged: (String? newValue) { if (newValue != null) setState(() => _selectedExpiry = newValue); },
                        items: _expiryOptions.entries.map((entry) => DropdownMenuItem<String>(value: entry.key, child: Text(entry.value))).toList(),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 38,
                        decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE0E0E0)), borderRadius: BorderRadius.circular(20)),
                        child: TextField(
                          controller: _chatController, style: const TextStyle(fontSize: 13), textDirection: TextDirection.rtl,
                          decoration: const InputDecoration(hintText: 'اكتب هنا...', border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: _sendMessage,
                      child: Container(width: 38, height: 38, decoration: BoxDecoration(color: const Color(0xFF1F497D), borderRadius: BorderRadius.circular(20)), child: const Icon(Icons.send, color: Colors.white, size: 16)),
                    )
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildMessageBubble(String text, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: isMe ? const Color(0xFF1F497D) : Colors.white, border: isMe ? null : Border.all(color: const Color(0xFFE0E0E0)), borderRadius: BorderRadius.circular(12)),
        child: Text(text, style: TextStyle(color: isMe ? Colors.white : Colors.black87, fontSize: 13, height: 1.4), textDirection: TextDirection.rtl),
      ),
    );
  }
}