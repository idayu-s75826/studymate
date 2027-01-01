import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../widgets/studymate_logo.dart';
import '../widgets/bottom_nav_bar.dart';
import 'assignment_screen.dart';
import 'profile_screen.dart';
import 'quiz_selection_screen.dart';
import 'subject_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  static const primary = Color(0xFF7656D6);
  static const background = Color(0xFFF8F6FF);
  static const dark = Color(0xFF292342);
  static const muted = Color(0xFF817B92);
  static const border = Color(0xFFECE8F5);

  final User? _user = FirebaseAuth.instance.currentUser;

  DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

  DateTime? _readDueDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  String _deadlineText(DateTime dueDate, DateTime today) {
    final days = _dateOnly(dueDate).difference(today).inDays;
    if (days < 0) return 'Overdue by ${days.abs()} ${days.abs() == 1 ? 'day' : 'days'}';
    if (days == 0) return 'Due today';
    if (days == 1) return 'Due tomorrow';
    return 'Due in $days days';
  }

  void _navigateTo(int index) {
    if (index == 0 || index == 2) return;
    final Widget? destination = switch (index) {
      1 => const SubjectScreen(),
      3 => const AssignmentScreen(),
      4 => const ProfileScreen(),
      _ => null,
    };
    if (destination == null) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => destination));
  }

  void _openProfile() => Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const ProfileScreen()),
  );

  Widget _profileAvatar(String imageUrl) => GestureDetector(
    onTap: _openProfile,
    child: CircleAvatar(
      radius: 22,
      backgroundColor: const Color(0xFFEAE4FA),
      child: ClipOval(
        child: SizedBox(
          width: 44,
          height: 44,
          child: imageUrl.isEmpty
              ? const Icon(Icons.person_outline_rounded, color: primary, size: 25)
              : Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.person_outline_rounded,
              color: primary,
              size: 25,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _pageHeader(String imageUrl, String firstName) => Container(
    padding: const EdgeInsets.fromLTRB(16, 15, 16, 17),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF65588F), Color(0xFF8174A8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(19),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const StudyMateLogo(size: 39),
        const SizedBox(width: 10),
        const Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('StudyMate', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
            SizedBox(height: 2),
            Text('YOUR ACADEMIC COMPANION', style: TextStyle(fontSize: 10, color: Color(0xFFE6EAF0))),
          ],
        )),
        _profileAvatar(imageUrl),
      ]),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 13),
        child: Divider(height: 1, color: Color(0x557FFFFFFF)),
      ),
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('YOUR STUDY SPACE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.1, color: Color(0xFFDCE4ED))),
          const SizedBox(height: 4),
          Text('Good day, $firstName!', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.4, color: Colors.white)),
          const SizedBox(height: 3),
          const Text('Ready to make progress today?', style: TextStyle(fontSize: 11, color: Color(0xFFE6EAF0))),
        ])),
        Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(color: const Color(0xFFF2B866).withOpacity(.20), borderRadius: BorderRadius.circular(14)),
          child: const Icon(Icons.wb_sunny_outlined, color: Color(0xFFF2B866), size: 24),
        ),
      ]),
    ]),
  );

  Widget _sectionHeading(String title, String subtitle, {IconData? icon}) => Row(
    children: [
      if (icon != null) ...[
        Icon(icon, color: primary, size: 19),
        const SizedBox(width: 8),
      ],
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: dark)),
            const SizedBox(height: 3),
            Text(subtitle, style: const TextStyle(fontSize: 11, color: muted)),
          ],
        ),
      ),
    ],
  );

  Widget _summaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) =>
      Expanded(
        child: SizedBox(
          height: 78,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color.withOpacity(.10),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: color, size: 19),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(value, style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: dark,
                      )),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          title,
                          maxLines: 1,
                          softWrap: false,
                          style: const TextStyle(fontSize: 11, color: muted),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  Widget _progressCard(int completed, int total, double progress) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: const Color(0xFFF0ECFA), borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('Assignment progress', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: dark)),
        Text('$completed of $total completed', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: primary)),
      ]),
      const SizedBox(height: 10),
      ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: LinearProgressIndicator(value: progress, minHeight: 7, backgroundColor: Colors.white, valueColor: const AlwaysStoppedAnimation(primary)),
      ),
    ]),
  );

  Widget _deadlineCount(String label, int count, Color color, Color pale, IconData icon) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(color: pale, borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            Icon(icon, color: color, size: 19),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$count', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: color)),
              Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
            ])),
          ]),
        ),
      );

  Widget _nextDeadline(Map<String, dynamic>? item, DateTime today) {
    if (item == null) {
      return Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: border), borderRadius: BorderRadius.circular(16)),
        child: const Row(children: [Icon(Icons.check_circle_outline_rounded, color: Color(0xFF4B9B78)), SizedBox(width: 10), Expanded(child: Text('You are all caught up. No upcoming deadlines!', style: TextStyle(fontSize: 12, color: dark, fontWeight: FontWeight.w600)))]),
      );
    }
    final dueDate = item['dueDate'] as DateTime;
    final days = _dateOnly(dueDate).difference(today).inDays;
    final urgency = days <= 1 ? const Color(0xFFC88927) : primary;
    final pale = days <= 1 ? const Color(0xFFFFF5E5) : const Color(0xFFF0ECFA);
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: pale, borderRadius: BorderRadius.circular(16), border: Border.all(color: urgency.withOpacity(.16))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.push_pin_outlined, color: urgency, size: 17),
          const SizedBox(width: 6),
          Text('NEXT DEADLINE', style: TextStyle(fontSize: 10, letterSpacing: .8, fontWeight: FontWeight.w900, color: urgency)),
          const Spacer(),
          Text(item['detail'].toString(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: urgency)),
        ]),
        const SizedBox(height: 9),
        Text(item['title'].toString(), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: dark)),
        if ((item['subject'] ?? '').toString().isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(item['subject'].toString(), style: const TextStyle(fontSize: 11, color: muted)),
        ],
        const SizedBox(height: 8),
        Row(children: [
          Icon(Icons.calendar_today_outlined, size: 13, color: urgency),
          const SizedBox(width: 6),
          Text('${dueDate.day}/${dueDate.month}/${dueDate.year}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: urgency)),
        ]),
      ]),
    );
  }

  Widget _upcomingTimeline(List<Map<String, dynamic>> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Padding(
        padding: EdgeInsets.only(top: 15, bottom: 10),
        child: Text('COMING UP', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .9, color: muted)),
      ),
      ...items.map((item) {
        final date = item['dueDate'] as DateTime;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 43, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(date.day.toString().padLeft(2, '0'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: primary)),
              Text(_month(date.month), style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: muted)),
            ])),
            Container(width: 3, height: 39, margin: const EdgeInsets.only(right: 12, top: 2), decoration: BoxDecoration(color: const Color(0xFFD8CFF0), borderRadius: BorderRadius.circular(4))),
            Expanded(child: Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item['title'].toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: dark)),
                const SizedBox(height: 3),
                Text('${(item['subject'] ?? '').toString().isEmpty ? 'Assignment' : item['subject']}  ·  ${item['detail']}', style: const TextStyle(fontSize: 10, color: muted)),
              ]),
            )),
          ]),
        );
      }),
    ]);
  }

  String _month(int month) => const ['', 'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'][month];

  Widget _revisionPrompt() => InkWell(
    borderRadius: BorderRadius.circular(14),
    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizSelectionScreen())),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(children: [
        Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(color: const Color(0xFFE8E2F5), borderRadius: BorderRadius.circular(13)),
          child: const Icon(Icons.quiz_outlined, color: primary, size: 22),
        ),
        const SizedBox(width: 12),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Make time for revision', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: dark)),
          SizedBox(height: 3),
          Text('Test your knowledge with a quick quiz.', style: TextStyle(fontSize: 10, color: muted)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: const Color(0xFF292342), borderRadius: BorderRadius.circular(20)),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            Text('Revise', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white)),
            SizedBox(width: 5),
            Icon(Icons.arrow_forward_rounded, size: 13, color: Colors.white),
          ]),
        ),
      ]),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (_user == null) {
      return const Scaffold(body: Center(child: Text('Please log in to view your dashboard.')));
    }

    final today = _dateOnly(DateTime.now());
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('Users').doc(_user!.uid).snapshots(),
          builder: (context, userSnapshot) {
            final userData = userSnapshot.data?.data();
            final name = (userData?['name'] ?? _user!.displayName ?? 'Student').toString().trim();
            final firstName = name.isEmpty ? 'Student' : name.split(' ').first;
            final imageUrl = (userData?['profileImageUrl'] ?? '').toString().trim();

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance.collection('Subjects').where('userId', isEqualTo: _user!.uid).snapshots(),
              builder: (context, subjectSnapshot) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance.collection('Assignments').where('userId', isEqualTo: _user!.uid).snapshots(),
                builder: (context, assignmentSnapshot) {
                  final subjects = subjectSnapshot.data?.docs ?? [];
                  final assignments = assignmentSnapshot.data?.docs ?? [];
                  final completed = assignments.where((doc) => (doc.data()['status'] ?? '').toString() == 'Completed').length;
                  final dueSoon = <Map<String, dynamic>>[];
                  final overdue = <Map<String, dynamic>>[];
                  final upcoming = <Map<String, dynamic>>[];

                  for (final doc in assignments) {
                    final data = doc.data();
                    if ((data['status'] ?? '').toString() == 'Completed') continue;
                    final dueDate = _readDueDate(data['dueDate']);
                    if (dueDate == null) continue;
                    final days = _dateOnly(dueDate).difference(today).inDays;
                    final item = {
                      'title': (data['title'] ?? 'Untitled assignment').toString(),
                      'subject': (data['subject'] ?? '').toString(),
                      'dueDate': dueDate,
                      'detail': _deadlineText(dueDate, today),
                    };
                    if (days < 0) {
                      overdue.add(item);
                    } else {
                      if (days <= 3) dueSoon.add(item);
                      if (days <= 7) upcoming.add(item);
                    }
                  }

                  int byDate(Map<String, dynamic> a, Map<String, dynamic> b) =>
                      (a['dueDate'] as DateTime).compareTo(b['dueDate'] as DateTime);
                  dueSoon.sort(byDate);
                  overdue.sort(byDate);
                  upcoming.sort(byDate);
                  final nextDeadline = upcoming.isEmpty ? null : upcoming.first;
                  final remainingUpcoming = upcoming.where((item) => item != nextDeadline).toList();
                  final total = assignments.length;
                  final progress = total == 0 ? 0.0 : completed / total;

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
                    children: [
                      _pageHeader(imageUrl, firstName),
                      const SizedBox(height: 23),
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0EDF7),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE5DFEF)),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          _sectionHeading('Academic Summary', 'Your learning at a glance', icon: Icons.insights_outlined),
                          const SizedBox(height: 13),
                          Row(children: [
                            _summaryCard(title: 'Subjects', value: subjectSnapshot.hasError ? '—' : subjects.length.toString(), icon: Icons.menu_book_rounded, color: primary),
                            const SizedBox(width: 11),
                            _summaryCard(title: 'Assignments', value: assignmentSnapshot.hasError ? '—' : total.toString(), icon: Icons.assignment_outlined, color: const Color(0xFF9A70C9)),
                          ]),
                          if (subjectSnapshot.hasError || assignmentSnapshot.hasError)
                            const Padding(padding: EdgeInsets.only(top: 8), child: Text('Some dashboard information could not be loaded. Please check your connection.', style: TextStyle(fontSize: 11, color: Colors.red))),
                          const SizedBox(height: 11),
                          _progressCard(completed, total, progress),
                        ]),
                      ),
                      const SizedBox(height: 27),
                      Container(
                        padding: const EdgeInsets.only(top: 17),
                        decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFE2DCEB), width: 1.2))),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          _sectionHeading('Smart Deadline Overview', 'Your upcoming tasks, organised by urgency.', icon: Icons.calendar_month_outlined),
                          const SizedBox(height: 13),
                          Row(children: [
                            _deadlineCount('Due soon', dueSoon.length, const Color(0xFFAD7628), const Color(0xFFFFF2DD), Icons.schedule_rounded),
                            const SizedBox(width: 10),
                            _deadlineCount('Overdue', overdue.length, const Color(0xFFC65359), const Color(0xFFFCEBEC), Icons.error_outline_rounded),
                          ]),
                          const SizedBox(height: 12),
                          _nextDeadline(nextDeadline, today),
                          _upcomingTimeline(remainingUpcoming),
                          if (overdue.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            const Text('NEEDS ATTENTION', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .9, color: Color(0xFFC65359))),
                            const SizedBox(height: 8),
                            ...overdue.map((item) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                              decoration: BoxDecoration(color: const Color(0xFFFFF5F5), border: Border.all(color: const Color(0xFFF3D8DA)), borderRadius: BorderRadius.circular(13)),
                              child: Row(children: [
                                const Icon(Icons.warning_amber_rounded, color: Color(0xFFC65359), size: 18),
                                const SizedBox(width: 9),
                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(item['title'].toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: dark)),
                                  const SizedBox(height: 2),
                                  Text(item['detail'].toString(), style: const TextStyle(fontSize: 10, color: Color(0xFFC65359))),
                                ])),
                              ]),
                            )),
                          ],
                        ]),
                      ),
                      const SizedBox(height: 17),
                      const Divider(height: 1, color: border),
                      const SizedBox(height: 8),
                      _revisionPrompt(),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: StudyMateBottomNavBar(currentIndex: _currentIndex, onTap: _navigateTo),
    );
  }
}
