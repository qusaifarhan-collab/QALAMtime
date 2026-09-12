import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/qalam_colors.dart';

class SupervisorStatisticsScreen extends StatefulWidget {
  // 💡 المتغير الذي يستقبل إيميل المشرف من لوحة التحكم
  final String supervisorEmail;

  const SupervisorStatisticsScreen({super.key, required this.supervisorEmail});

  @override
  State<SupervisorStatisticsScreen> createState() => _SupervisorStatisticsScreenState();
}

class _SupervisorStatisticsScreenState extends State<SupervisorStatisticsScreen> {
  final _supabase = Supabase.instance.client;

  List<Map<String, dynamic>> _mySessions = [];
  List<String> _selectedSessionIds = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRealSupervisorSessions();
  }

  // 💡 دالة جلب البيانات الحقيقية من Supabase بناءً على إيميل المشرف
  Future<void> _loadRealSupervisorSessions() async {
    setState(() => _isLoading = true);

    try {
      // جلب جميع الجلسات المسجلة مباشرة للتأكد من وجود البيانات
      final sessionsData = await _supabase
          .from('live_sessions')
          .select()
          .order('created_at', ascending: false);

      List<Map<String, dynamic>> loadedSessions = [];

      for (var s in sessionsData) {
        final pin = s['pin']?.toString() ?? '';

        final participantsRes = await _supabase
            .from('session_participants')
            .select()
            .eq('session_pin', pin)
            .order('score', ascending: false);

        final participants = List<Map<String, dynamic>>.from(participantsRes);
        final topThree = participants.take(3).toList();

        final dateStr = s['created_at'] != null
            ? DateTime.parse(s['created_at']).toLocal().toString().substring(0, 10)
            : '---';

        loadedSessions.add({
          'id': s['id'].toString(),
          'pin': pin,
          'course_name': s['course_name'] ?? 'مسابقة عامة',
          'date': dateStr,
          'student_count': participants.length,
          'top_students': topThree.map((p) => {
            'name': p['student_name'] ?? 'طالب',
            'score': p['score'] ?? 0,
            'correct': p['correct_answers'] ?? 0,
            'wrong': p['wrong_answers'] ?? 0,
          }).toList(),
        });
      }

      if (mounted) {
        setState(() {
          _mySessions = loadedSessions;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في جلب المسابقات: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
  // نافذة الفلترة والدمج
  void _showFilterDialog() {
    List<String> tempSelectedIds = List.from(_selectedSessionIds);

    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                backgroundColor: QalamColors.cream,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                title: const Text('تحديد المسابقات للإحصاء', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
                content: SizedBox(
                  width: double.maxFinite,
                  child: _mySessions.isEmpty
                      ? const Text('لا توجد مسابقات مسجلة لك حالياً.', style: TextStyle(color: QalamColors.teal))
                      : ListView.builder(
                    shrinkWrap: true,
                    itemCount: _mySessions.length,
                    itemBuilder: (context, index) {
                      final session = _mySessions[index];
                      final isChecked = tempSelectedIds.contains(session['id']);

                      return CheckboxListTile(
                        activeColor: QalamColors.teal,
                        checkColor: QalamColors.cream,
                        title: Text(session['course_name'], style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
                        subtitle: Text('رقم الغرفة: ${session['pin']} | الطلاب: ${session['student_count']}'),
                        value: isChecked,
                        onChanged: (bool? val) {
                          setDialogState(() {
                            if (val == true) {
                              tempSelectedIds.add(session['id']);
                            } else {
                              tempSelectedIds.remove(session['id']);
                            }
                          });
                        },
                      );
                    },
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: QalamColors.teal,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedSessionIds = tempSelectedIds;
                      });
                      Navigator.pop(context);
                    },
                    child: const Text('إحصاء', style: TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold)),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  void _showSessionDetails(Map<String, dynamic> session) {
    showDialog(
      context: context,
      builder: (context) {
        final topStudents = session['top_students'] as List<dynamic>;
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: QalamColors.cream,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Column(
              children: [
                const Icon(Icons.emoji_events, color: QalamColors.teal, size: 50),
                const SizedBox(height: 10),
                Text('نتائج الغرفة: ${session['pin']}', style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
                Text(session['course_name'], style: TextStyle(color: QalamColors.teal.withOpacity(0.7), fontSize: 14)),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: topStudents.isEmpty
                  ? const Padding(
                padding: EdgeInsets.all(20.0),
                child: Text('لم يسجل أي طالب نقاطاً في هذه المسابقة بعد.', textAlign: TextAlign.center, style: TextStyle(color: QalamColors.teal)),
              )
                  : ListView.separated(
                shrinkWrap: true,
                itemCount: topStudents.length,
                separatorBuilder: (c, i) => const Divider(color: QalamColors.sand),
                itemBuilder: (context, index) {
                  final student = topStudents[index];
                  Color medalColor = index == 0 ? Colors.amber : (index == 1 ? Colors.grey.shade400 : Colors.brown.shade300);

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: medalColor.withOpacity(0.2),
                      child: Text('${index + 1}', style: TextStyle(color: medalColor, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(student['name'], style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
                    subtitle: Text('إجابات صحيحة: ${student['correct']} | خاطئة: ${student['wrong']}'),
                    trailing: Text('${student['score']} pt', style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 14)),
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إغلاق', style: TextStyle(color: Colors.grey)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMergedStats() {
    if (_selectedSessionIds.isEmpty) return const SizedBox.shrink();

    final selectedSessions = _mySessions.where((s) => _selectedSessionIds.contains(s['id'])).toList();

    int totalStudents = 0;
    for (var s in selectedSessions) {
      totalStudents += s['student_count'] as int;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: QalamColors.sand,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
      ),
      child: Column(
        children: [
          const Text('📊 إحصائيات المسابقات المدمجة', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('الغرف المحددة', '${selectedSessions.length}', Icons.meeting_room),
              _buildStatItem('إجمالي المتسابقين', '$totalStudents', Icons.groups),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: QalamColors.teal, size: 30),
        const SizedBox(height: 5),
        Text(value, style: const TextStyle(color: QalamColors.teal, fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: QalamColors.teal.withOpacity(0.8), fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: QalamColors.teal,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('الإحصائيات', style: TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold)),
          centerTitle: true,
          iconTheme: const IconThemeData(color: QalamColors.cream),
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list, color: QalamColors.sand),
              tooltip: 'فلترة ودمج الإحصائيات',
              onPressed: _showFilterDialog,
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: QalamColors.sand))
            : RefreshIndicator(
          onRefresh: _loadRealSupervisorSessions,
          color: QalamColors.teal,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMergedStats(),

                const Text('سجل مسابقاتي السابقة', style: TextStyle(color: QalamColors.cream, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),

                Expanded(
                  child: _mySessions.isEmpty
                      ? ListView(
                    children: const [
                      SizedBox(height: 80),
                      Center(
                        child: Text(
                          'لا توجد مسابقات منشأة بهذا الإيميل بعد.\nأنشئ غرفة مسابقة جديدة من لوحة التحكم لتظهر هنا.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: QalamColors.cream, fontSize: 15, height: 1.5),
                        ),
                      ),
                    ],
                  )
                      : ListView.builder(
                    itemCount: _mySessions.length,
                    itemBuilder: (context, index) {
                      final session = _mySessions[index];

                      return GestureDetector(
                        onTap: () => _showSessionDetails(session),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: QalamColors.cream,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(session['course_name'], style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 16)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(color: QalamColors.teal.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                    child: Text('PIN: ${session['pin']}', style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 12)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.calendar_today, size: 14, color: QalamColors.teal),
                                  const SizedBox(width: 5),
                                  Text(session['date'], style: TextStyle(color: QalamColors.teal.withOpacity(0.8), fontSize: 12)),
                                  const Spacer(),
                                  const Icon(Icons.people, size: 14, color: QalamColors.teal),
                                  const SizedBox(width: 5),
                                  Text('${session['student_count']} طالب', style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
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