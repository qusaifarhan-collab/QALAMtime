import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/qalam_colors.dart';

class FocusTimerScreen extends StatefulWidget {
  final String? roomId;
  final bool embedded;

  const FocusTimerScreen({super.key, this.roomId, this.embedded = false});

  @override
  State<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends State<FocusTimerScreen> {
  final _supabase = Supabase.instance.client;
  final List<int> timeOptions = [15, 25, 45, 60, 90, 120, 180];
  int _selectedMinutes = 25;
  late int _remainingSeconds;
  Timer? _timer;
  bool _isRunning = false;

  bool _isFocusTimerTab = true;

  // --- متغيرات الغرفة الجماعية الحقيقية ---
  bool _isInStudyRoom = false;
  bool _isHost = false;
  String _roomCode = '';
  List<String> _participants = [];
  RealtimeChannel? _roomChannel;

  // معرف واسم المستخدم الحالي (مبني على الجلسة أو معرف مؤقت)
  late final String _myUserId;
  late final String _myUserName;

  // --- نظام التحفيز والتطور الطبي ---
  int _totalCompletedSessions = 0;

  String get _currentEvolutionStage {
    if (_totalCompletedSessions < 5) return 'خلية (Cell)';
    if (_totalCompletedSessions < 15) return 'نسيج (Tissue)';
    if (_totalCompletedSessions < 30) return 'عضو (Organ)';
    if (_totalCompletedSessions < 50) return 'جهاز (System)';
    return 'جسم إنسان متكامل (Human Body)';
  }

  IconData get _currentEvolutionIcon {
    if (_totalCompletedSessions < 5) return Icons.science_outlined;
    if (_totalCompletedSessions < 15) return Icons.layers_outlined;
    if (_totalCompletedSessions < 30) return Icons.favorite_border;
    if (_totalCompletedSessions < 50) return Icons.accessibility_new;
    return Icons.emoji_people;
  }

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _selectedMinutes * 60;

    final user = _supabase.auth.currentUser;
    _myUserId = user?.id ?? 'guest_${Random().nextInt(99999)}';
    _myUserName = user?.email?.split('@').first ?? 'طالب_${Random().nextInt(999)}';

    if (widget.roomId != null) {
      _isFocusTimerTab = false;
      _joinRoom(widget.roomId!);
    }
  }

  // --- إدارة المؤقت ---
  void _startTimer() {
    if (_timer != null) _timer!.cancel();
    setState(() => _isRunning = true);

    if (_isInStudyRoom && _isHost) {
      _supabase
          .from('study_rooms')
          .update({'is_running': true, 'started_at': DateTime.now().toIso8601String()})
          .eq('room_code', _roomCode)
          .then((_) {});
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _timer!.cancel();
          _isRunning = false;
          _showRewardDialog();
        }
      });
    });
  }

  void _pauseTimer() {
    if (_timer != null) _timer!.cancel();
    setState(() => _isRunning = false);

    if (_isInStudyRoom && _isHost) {
      _supabase
          .from('study_rooms')
          .update({'is_running': false})
          .eq('room_code', _roomCode)
          .then((_) {});
    }
  }

  void _resetTimer() {
    if (_timer != null) _timer!.cancel();
    setState(() {
      _remainingSeconds = _selectedMinutes * 60;
      _isRunning = false;
    });

    if (_isInStudyRoom && _isHost) {
      _supabase
          .from('study_rooms')
          .update({'is_running': false, 'duration_minutes': _selectedMinutes})
          .eq('room_code', _roomCode)
          .then((_) {});
    }
  }

  // --- دوال الربط الحقيقي بـ Supabase ---
  Future<void> _createRoom() async {
    final code = (Random().nextInt(900000) + 100000).toString();
    try {
      await _supabase.from('study_rooms').insert({
        'room_code': code,
        'host_id': _myUserId,
        'host_name': _myUserName,
        'duration_minutes': _selectedMinutes,
        'is_running': false,
      });

      await _supabase.from('study_room_participants').insert({
        'room_code': code,
        'user_id': _myUserId,
        'user_name': '$_myUserName (المستضيف)',
      });

      setState(() {
        _isHost = true;
        _isInStudyRoom = true;
        _roomCode = code;
        _participants = ['$_myUserName (المستضيف)'];
      });

      _subscribeToRoomRealtime(code);
    } catch (e) {
      _showSnackbar('تعذر إنشاء الغرفة: $e', isError: true);
    }
  }

  Future<void> _joinRoom(String code) async {
    try {
      final res = await _supabase.from('study_rooms').select().eq('room_code', code).maybeSingle();
      if (res == null) {
        _showSnackbar('رمز الغرفة غير صحيح أو تم إغلاقها', isError: true);
        return;
      }

      await _supabase.from('study_room_participants').upsert({
        'room_code': code,
        'user_id': _myUserId,
        'user_name': _myUserName,
      });

      setState(() {
        _isHost = (res['host_id'] == _myUserId);
        _isInStudyRoom = true;
        _roomCode = code;
        _selectedMinutes = res['duration_minutes'] ?? 25;
        _remainingSeconds = _selectedMinutes * 60;
      });

      _fetchParticipants(code);
      _subscribeToRoomRealtime(code);
    } catch (e) {
      _showSnackbar('حدث خطأ أثناء الانضمام: $e', isError: true);
    }
  }

  Future<void> _fetchParticipants(String code) async {
    final res = await _supabase.from('study_room_participants').select('user_name').eq('room_code', code);
    if (mounted) {
      setState(() {
        _participants = List<Map<String, dynamic>>.from(res)
            .map((item) => item['user_name'].toString())
            .toList();
      });
    }
  }

  void _subscribeToRoomRealtime(String code) {
    _roomChannel?.unsubscribe();

    _roomChannel = _supabase.channel('study_room_$code');

    // 1. الاستماع لتحديثات مؤقت الغرفة
    _roomChannel!.onPostgresChanges(
      event: PostgresChangeEvent.update,
      schema: 'public',
      table: 'study_rooms',
      filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'room_code', value: code),
      callback: (payload) {
        final newRecord = payload.newRecord;
        bool serverIsRunning = newRecord['is_running'] ?? false;
        int duration = newRecord['duration_minutes'] ?? 25;

        if (!_isHost) {
          if (serverIsRunning && !_isRunning) {
            _startTimer();
          } else if (!serverIsRunning && _isRunning) {
            _pauseTimer();
          }

          if (_selectedMinutes != duration && !_isRunning) {
            setState(() {
              _selectedMinutes = duration;
              _remainingSeconds = duration * 60;
            });
          }
        }
      },
    );

    // 2. الاستماع لدخول ومغادرة المشاركين لحظياً
    _roomChannel!.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'study_room_participants',
      filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'room_code', value: code),
      callback: (_) => _fetchParticipants(code),
    );

    _roomChannel!.subscribe();
  }

  Future<void> _leaveRoom() async {
    _pauseTimer();
    try {
      await _supabase
          .from('study_room_participants')
          .delete()
          .eq('room_code', _roomCode)
          .eq('user_id', _myUserId);

      if (_isHost) {
        await _supabase.from('study_rooms').delete().eq('room_code', _roomCode);
      }
    } catch (_) {}

    _roomChannel?.unsubscribe();
    _roomChannel = null;

    setState(() {
      _isInStudyRoom = false;
      _isHost = false;
      _roomCode = '';
      _participants.clear();
      _remainingSeconds = _selectedMinutes * 60;
    });
  }

  void _showSnackbar(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: isError ? Colors.red : Colors.green),
    );
  }

  void _showRewardDialog() {
    setState(() => _totalCompletedSessions++);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: QalamColors.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('أحسنت! اكتملت جلسة التركيز', textAlign: TextAlign.center, style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_currentEvolutionIcon, size: 80, color: Colors.green),
            const SizedBox(height: 15),
            const Text('لقد ساهم تركيزك في بناء وتطوير المجسم الطبي:', textAlign: TextAlign.center),
            const SizedBox(height: 10),
            Text('المرحلة الحالية: $_currentEvolutionStage', style: const TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal, fontSize: 18)),
            const SizedBox(height: 15),
            LinearProgressIndicator(
              value: (_totalCompletedSessions % 5) / 5.0,
              backgroundColor: Colors.grey.shade300,
              color: Colors.green,
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
            ),
            const SizedBox(height: 5),
            Text('التقدم للمرحلة القادمة: ${_totalCompletedSessions % 5}/5', style: const TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: QalamColors.teal),
            onPressed: () {
              Navigator.pop(context);
              _resetTimer();
            },
            child: const Text('استمرار', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  String get timerText {
    int hours = _remainingSeconds ~/ 3600;
    int minutes = (_remainingSeconds % 3600) ~/ 60;
    int seconds = _remainingSeconds % 60;
    if (hours > 0) {
      return '${hours.toString()}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  double get progress => _remainingSeconds / (_selectedMinutes * 60);

  @override
  void dispose() {
    _timer?.cancel();
    _roomChannel?.unsubscribe();
    super.dispose();
  }

  Widget _buildRoomSetup() {
    final codeController = TextEditingController();
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(color: QalamColors.cream, borderRadius: BorderRadius.circular(20)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.groups, size: 60, color: QalamColors.teal),
          const SizedBox(height: 10),
          const Text('المذاكرة الجماعية', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: QalamColors.teal)),
          const SizedBox(height: 5),
          const Text('شارك أصدقاءك جلسة التركيز للحصول على تحفيز أكبر وبناء المجسمات معاً.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black87)),
          const SizedBox(height: 25),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: QalamColors.teal, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('إنشاء غرفة تركيز جديدة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              onPressed: _createRoom,
            ),
          ),
          const SizedBox(height: 15),
          const Row(children: [Expanded(child: Divider()), Padding(padding: EdgeInsets.symmetric(horizontal: 8.0), child: Text('أو')), Expanded(child: Divider())]),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: codeController,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'أدخل كود الغرفة',
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: QalamColors.sand, foregroundColor: QalamColors.teal, padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                onPressed: () {
                  if (codeController.text.trim().isNotEmpty) {
                    _joinRoom(codeController.text.trim());
                  }
                },
                child: const Text('انضمام', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveRoom() {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(color: QalamColors.cream, borderRadius: BorderRadius.circular(20)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('رمز الغرفة: $_roomCode', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: QalamColors.teal)),
              IconButton(icon: const Icon(Icons.exit_to_app, color: Colors.red), onPressed: _leaveRoom, tooltip: 'مغادرة الغرفة'),
            ],
          ),
          const Divider(),
          const Text('الطلاب المتواجدون:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _participants.map((p) => Chip(
              avatar: const CircleAvatar(backgroundColor: QalamColors.teal, child: Icon(Icons.person, color: Colors.white, size: 15)),
              label: Text(p),
              backgroundColor: QalamColors.sand.withOpacity(0.3),
            )).toList(),
          ),
          const SizedBox(height: 20),
          if (!_isRunning && _isHost) ...[
            const Text('أنت المستضيف. ابدأ المؤقت ليتم تزامنه مع البقية.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 12)),
          ] else if (!_isRunning && !_isHost) ...[
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: QalamColors.teal)),
                SizedBox(width: 10),
                Text('بانتظار المستضيف لبدء جلسة التركيز...', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
              ],
            )
          ] else ...[
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.mic_off, color: Colors.red, size: 18),
                SizedBox(width: 5),
                Text('الجميع في وضع التركيز العميق الآن...', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              ],
            )
          ]
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              height: 55,
              decoration: BoxDecoration(color: QalamColors.cream.withOpacity(0.8), borderRadius: BorderRadius.circular(30)),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        if (_isRunning) return;
                        setState(() => _isFocusTimerTab = false);
                      },
                      child: Container(
                        decoration: BoxDecoration(color: !_isFocusTimerTab ? QalamColors.cream : Colors.transparent, borderRadius: BorderRadius.circular(30)),
                        alignment: Alignment.center,
                        child: Text(
                          'Study Room',
                          style: TextStyle(color: !_isFocusTimerTab ? QalamColors.teal : QalamColors.teal.withOpacity(0.6), fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        if (_isRunning) return;
                        setState(() => _isFocusTimerTab = true);
                      },
                      child: Container(
                        decoration: BoxDecoration(color: _isFocusTimerTab ? QalamColors.cream : Colors.transparent, borderRadius: BorderRadius.circular(30)),
                        alignment: Alignment.center,
                        child: Text(
                          'Focus Timer',
                          style: TextStyle(color: _isFocusTimerTab ? QalamColors.teal : QalamColors.teal.withOpacity(0.6), fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            if (_isFocusTimerTab || _isInStudyRoom) ...[
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 280,
                    height: 280,
                    child: CircularProgressIndicator(value: 1.0, strokeWidth: 12, valueColor: AlwaysStoppedAnimation<Color>(QalamColors.cream.withOpacity(0.3))),
                  ),
                  SizedBox(
                    width: 280,
                    height: 280,
                    child: CircularProgressIndicator(value: progress, strokeWidth: 12, backgroundColor: Colors.transparent, valueColor: const AlwaysStoppedAnimation<Color>(QalamColors.cream)),
                  ),
                  Container(
                    width: 250,
                    height: 250,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: QalamColors.cream),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          timerText,
                          style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold, color: QalamColors.teal, letterSpacing: 1.5),
                        ),
                        const SizedBox(height: 5),
                        Icon(_currentEvolutionIcon, color: QalamColors.teal, size: 30),
                        const SizedBox(height: 5),
                        Text(
                          _currentEvolutionStage.toUpperCase(),
                          style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 40),
            if (!_isFocusTimerTab) ...[
              if (!_isInStudyRoom)
                _buildRoomSetup()
              else
                _buildActiveRoom(),
              const SizedBox(height: 30),
            ],
            if (_isFocusTimerTab || (_isInStudyRoom && _isHost)) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton.icon(
                    onPressed: _isRunning ? _pauseTimer : _startTimer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: QalamColors.sand,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow, color: QalamColors.teal, size: 28),
                    label: Text(
                      _isRunning ? 'Pause Focus' : 'Start Focus',
                      style: const TextStyle(fontSize: 20, color: QalamColors.teal, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
            if (_isFocusTimerTab || (_isInStudyRoom && _isHost)) ...[
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: _resetTimer,
                    child: const Text('إعادة الضبط', style: TextStyle(color: QalamColors.cream, decoration: TextDecoration.underline)),
                  ),
                  const Text('|', style: TextStyle(color: QalamColors.cream)),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      dropdownColor: QalamColors.teal,
                      icon: const Icon(Icons.arrow_drop_down, color: QalamColors.cream),
                      style: const TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold),
                      value: _selectedMinutes,
                      items: timeOptions.map((int val) => DropdownMenuItem<int>(
                          value: val,
                          child: Text(val >= 60 ? '${val ~/ 60} ساعة' : '$val دقيقة')
                      )).toList(),
                      onChanged: _isRunning ? null : (val) {
                        setState(() {
                          _selectedMinutes = val!;
                          _remainingSeconds = _selectedMinutes * 60;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 30),
          ],
        ),
      ),
    );

    if (widget.embedded) return body;

    return Scaffold(
      backgroundColor: QalamColors.teal,
      body: body,
    );
  }
}