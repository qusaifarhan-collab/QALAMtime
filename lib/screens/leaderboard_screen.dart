import 'package:flutter/material.dart';
import '../theme/qalam_colors.dart';
// import '../services/competition_service.dart'; // قم بتفعيله عندما تكون قاعدة البيانات جاهزة تماماً

class LeaderboardScreen extends StatefulWidget {
  final int finalScore;
  final String roomId;
  final String studentName;

  // 💡 المتغيرات الجديدة التي طلبناها من شاشة الأسئلة
  final int correctAnswers;
  final int totalQuestions;
  final int timeConsumed;

  const LeaderboardScreen({
    super.key,
    required this.finalScore,
    required this.roomId,
    required this.studentName,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.timeConsumed,
  });

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  // final CompetitionService _competitionService = CompetitionService();

  // بيانات وهمية للتجربة السريعة للواجهة (احذفها عند تفعيل قاعدة البيانات)
  List<Map<String, dynamic>> _leaderboard = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _saveAndFetchLeaderboard();
  }

  Future<void> _saveAndFetchLeaderboard() async {
    /*
    // ---- الكود الحقيقي الخاص بك (قم بفك التعليق عنه لاحقاً) ----
    await _competitionService.submitStudentScore(widget.roomId, widget.studentName, widget.finalScore);
    await Future.delayed(const Duration(seconds: 1));
    final topStudents = await _competitionService.getLeaderboard(widget.roomId);
    */

    // ---- محاكاة للنتيجة لتجربة التصميم الآن (تم إضافة الدرجات والوقت للوهميين) ----
    await Future.delayed(const Duration(seconds: 2));
    final topStudents = [
      {'student_name': 'Dr. Ahmed', 'score': 4500, 'correct_answers': 10, 'total_questions': 10, 'time_consumed_seconds': 45},
      {'student_name': 'Dr. Sarah', 'score': 4200, 'correct_answers': 9, 'total_questions': 10, 'time_consumed_seconds': 52},
      {
        'student_name': widget.studentName,
        'score': widget.finalScore,
        'correct_answers': widget.correctAnswers,
        'total_questions': widget.totalQuestions,
        'time_consumed_seconds': widget.timeConsumed,
      }, // الطالب الحالي
      {'student_name': 'Dr. Ali', 'score': 3100, 'correct_answers': 7, 'total_questions': 10, 'time_consumed_seconds': 60},
      {'student_name': 'Dr. Fatima', 'score': 2800, 'correct_answers': 6, 'total_questions': 10, 'time_consumed_seconds': 65},
    ];
    // ترتيب تنازلي حسب النقاط
    topStudents.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));

    if (mounted) {
      setState(() {
        _leaderboard = topStudents;
        _isLoading = false;
      });
    }
  }

  // دالة لجلب أيقونة المركز
  Widget _getRankIcon(int index) {
    if (index == 0) return const Text('🥇', style: TextStyle(fontSize: 28));
    if (index == 1) return const Text('🥈', style: TextStyle(fontSize: 28));
    if (index == 2) return const Text('🥉', style: TextStyle(fontSize: 28));
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: QalamColors.teal.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Text('${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal, fontSize: 14)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr, // ليتناسب مع تصميم الساحة (Arena)
      child: Scaffold(
        backgroundColor: QalamColors.teal,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            'QALAM-Q Champions',
            style: TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold, fontSize: 22),
          ),
          centerTitle: true,
          automaticallyImplyLeading: false, // منع الرجوع للخلف أثناء عرض النتائج
        ),
        body: _isLoading
            ? const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: QalamColors.sand),
              SizedBox(height: 16),
              Text('Calculating final scores...', style: TextStyle(color: QalamColors.cream, fontSize: 16)),
            ],
          ),
        )
            : Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
          child: Column(
            children: [
              // 1. بطاقة نتيجة الطالب الحالي (تم إضافة الدرجة والوقت بداخلها)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 24, bottom: 15, left: 24, right: 24),
                decoration: BoxDecoration(
                  color: QalamColors.cream,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: QalamColors.sand, width: 3),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5)),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'YOUR FINAL SCORE',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: QalamColors.teal, letterSpacing: 2),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${widget.finalScore}',
                      style: const TextStyle(fontSize: 60, fontWeight: FontWeight.w900, color: QalamColors.teal, height: 1.0),
                    ),
                    const SizedBox(height: 5),
                    const Text('Points', style: TextStyle(fontSize: 16, color: QalamColors.teal, fontWeight: FontWeight.bold)),

                    // خط فاصل أنيق
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      child: Divider(color: QalamColors.teal.withOpacity(0.2), thickness: 2),
                    ),

                    // 💡 عرض الدرجة والوقت
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            const Text('الدرجة', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 4),
                            Text('${widget.correctAnswers}/${widget.totalQuestions}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green.shade700)),
                          ],
                        ),
                        Container(width: 2, height: 40, color: QalamColors.teal.withOpacity(0.2)),
                        Column(
                          children: [
                            const Text('الوقت', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 4),
                            Text('${widget.timeConsumed} ث', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.orange.shade700)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 35),

              // 2. عنوان القائمة
              Row(
                children: [
                  const Icon(Icons.leaderboard, color: QalamColors.sand),
                  const SizedBox(width: 10),
                  const Text(
                    'Live Leaderboard',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: QalamColors.cream),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: QalamColors.sand.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                    child: Text('${_leaderboard.length} Players', style: const TextStyle(color: QalamColors.sand, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              // 3. قائمة الأوائل
              Expanded(
                child: _leaderboard.isEmpty
                    ? const Center(child: Text('No results yet.', style: TextStyle(color: Colors.white70)))
                    : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: _leaderboard.length,
                  itemBuilder: (context, index) {
                    final student = _leaderboard[index];
                    final isMe = student['student_name'] == widget.studentName;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: isMe ? QalamColors.sand : QalamColors.cream,
                        borderRadius: BorderRadius.circular(16),
                        border: isMe ? Border.all(color: Colors.white, width: 2) : null,
                        boxShadow: isMe ? [BoxShadow(color: QalamColors.sand.withOpacity(0.5), blurRadius: 8, spreadRadius: 1)] : [],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        leading: _getRankIcon(index),
                        title: Text(
                          student['student_name'],
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: QalamColors.teal,
                            fontSize: isMe ? 18 : 16,
                          ),
                        ),
                        // 💡 إضافة الدرجة والوقت تحت اسم كل طالب
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            'الدرجة: ${student['correct_answers']} | الوقت: ${student['time_consumed_seconds']} ث',
                            style: TextStyle(fontSize: 12, color: QalamColors.teal.withOpacity(0.7), fontWeight: FontWeight.bold),
                          ),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${student['score']}',
                              style: TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal, fontSize: isMe ? 20 : 18),
                            ),
                            Text('pts', style: TextStyle(fontSize: 10, color: QalamColors.teal.withOpacity(0.7), fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // 4. زر الخروج
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: QalamColors.cream,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  icon: const Icon(Icons.exit_to_app, color: Colors.redAccent),
                  label: const Text(
                    'Exit Arena',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: QalamColors.teal),
                  ),
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}