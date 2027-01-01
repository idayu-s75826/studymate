
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../data/quiz_questions.dart';

class QuizHistoryScreen extends StatelessWidget {
  const QuizHistoryScreen({super.key});

  static const Color primary = Color(0xFF7656D6);
  static const Color background = Color(0xFFF8F6FF);
  static const Color darkText = Color(0xFF292342);
  static const Color mutedText = Color(0xFF89849E);
  static const Color successColor = Color(0xFF26966F);
  static const Color warningColor = Color(0xFFE45C83);

  String _formatDate(dynamic timestamp) {
    if (timestamp is! Timestamp) return 'Date unavailable';
    final date = timestamp.toDate();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} ${date.year}';
  }

  Future<void> _deleteAttempt(
      BuildContext context, String documentId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Quiz History?',
            style: TextStyle(
                color: darkText, fontWeight: FontWeight.bold)),
        content: const Text(
            'Are you sure you want to delete this quiz attempt? '
                'This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel',
                style: TextStyle(color: mutedText)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete',
                style: TextStyle(
                    color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await FirebaseFirestore.instance
          .collection('QuizResults')
          .doc(documentId)
          .delete();

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Quiz history deleted successfully.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to delete quiz history.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openAttempt(BuildContext context, Map<String, dynamic> data) {
    final rawQuestions = data['questions'];

    if (rawQuestions is! List || rawQuestions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Question details are unavailable for this attempt.'),
        ),
      );
      return;
    }

    final questions = rawQuestions.map((item) {
      final q = Map<String, dynamic>.from(item as Map);
      return QuizQuestion(
        question: q['question']?.toString() ?? '',
        options: List<String>.from(q['options'] ?? []),
        correctAnswer: q['correctAnswer'] as int? ?? 0,
        explanation: q['explanation']?.toString() ?? '',
      );
    }).toList();

    final rawAnswers = data['userAnswers'];
    final answers = rawAnswers is List
        ? rawAnswers.map<int?>((a) => a is int ? a : null).toList()
        : <int?>[];

    while (answers.length < questions.length) {
      answers.add(null);
    }

    Navigator.pushNamed(context, '/quiz-results', arguments: {
      'subjectCode': data['subjectCode'] ?? '',
      'subjectName': data['subjectName'] ?? 'Unknown Subject',
      'score': data['score'] ?? 0,
      'totalQuestions': data['totalQuestions'] ?? questions.length,
      'questions': questions,
      'userAnswers': answers,
      'difficulty': data['difficulty'] ?? 'Not specified',
      'source': data['source'] ?? 'General Quiz',
      'isHistoryReview': true,
    });
  }

  Widget _buildPageTitle() => Padding(
    padding: const EdgeInsets.fromLTRB(4, 15, 4, 20),
    child: Row(
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: const Color(0xFFECE6FF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.history_rounded,
              color: primary, size: 49),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Quiz History',
                  style: TextStyle(
                      color: darkText,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      height: 1.15)),
              const SizedBox(height: 6),
              const Text('Review your previous quiz attempts.',
                  style: TextStyle(
                      color: mutedText, fontSize: 13, height: 1.3)),
              const SizedBox(height: 10),
              Container(
                width: 76,
                height: 4,
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildOverviewCard(int total, double average) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [
          Color(0xFFAC72E6),
          Color(0xFF7650D0),
          Color(0xFF9A69DE),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(21),
      boxShadow: [
        BoxShadow(
          color: primary.withValues(alpha: 0.18),
          blurRadius: 11,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Row(
      children: [
        const Expanded(
          flex: 2,
          child: Center(
            child: Icon(Icons.assignment_turned_in_rounded,
                color: Colors.white, size: 37),
          ),
        ),
        _overviewDivider(),
        Expanded(
          flex: 3,
          child: _overviewItem('$total', 'Total Quizzes'),
        ),
        _overviewDivider(),
        Expanded(
          flex: 3,
          child: _overviewItem(
              '${average.toStringAsFixed(0)}%', 'Average Score'),
        ),
      ],
    ),
  );

  Widget _overviewDivider() => Container(
    width: 1.3,
    height: 57,
    color: Colors.white.withValues(alpha: 0.5),
  );

  Widget _overviewItem(String value, String label) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 5),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(value,
            maxLines: 1,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.w800)),
        const SizedBox(height: 3),
        Text(label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w500)),
      ],
    ),
  );

  Widget _buildRecentHeading() => Row(
    children: [
      const Expanded(
        child: Text('Recent Attempts',
            style: TextStyle(
                color: darkText,
                fontSize: 20,
                fontWeight: FontWeight.w800)),
      ),
      Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 15, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFFECE6FF),
          borderRadius: BorderRadius.circular(25),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('All',
                style: TextStyle(
                    color: darkText,
                    fontSize: 13,
                    fontWeight: FontWeight.bold)),
            SizedBox(width: 7),
            Icon(Icons.keyboard_arrow_down_rounded,
                color: primary, size: 19),
          ],
        ),
      ),
    ],
  );

  Widget _buildAttemptCard(
      BuildContext context,
      QueryDocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data();
    final score = (data['score'] as num?)?.toInt() ?? 0;
    final total = (data['totalQuestions'] as num?)?.toInt() ?? 0;
    final percentage = total == 0 ? 0.0 : score / total * 100;
    final progress = (percentage / 100).clamp(0.0, 1.0);
    final passed = percentage >= 50;
    final statusColor = passed ? successColor : warningColor;
    final subject = data['subjectName']?.toString() ?? 'Unknown Subject';
    final code = data['subjectCode']?.toString() ?? '';
    final difficulty = data['difficulty']?.toString() ?? 'Not specified';
    final level = difficulty.toLowerCase();
    final difficultyColor = level == 'easy'
        ? successColor
        : level == 'hard'
        ? warningColor
        : const Color(0xFFE58A2E);
    final performance = percentage >= 80
        ? 'Good performance'
        : percentage >= 50
        ? 'Keep it up!'
        : 'Keep practising';

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8E1F5)),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.045),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 53,
                height: 53,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0EBFF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.menu_book_rounded,
                    color: primary, size: 30),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(subject,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: darkText,
                            fontSize: 15,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                      [if (code.isNotEmpty) code,
                        _formatDate(data['createdAt'])].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: mutedText,
                          fontSize: 11,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              _statusBadge(passed, statusColor),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('YOUR SCORE',
                        style: TextStyle(
                            color: mutedText,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3)),
                    const SizedBox(height: 2),
                    Text('$score/$total',
                        style: const TextStyle(
                            color: darkText,
                            fontSize: 23,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              Container(
                  width: 1.3,
                  height: 51,
                  color: const Color(0xFFDCD2F3)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${percentage.toStringAsFixed(0)}%',
                          style: TextStyle(
                              color: statusColor,
                              fontSize: 23,
                              fontWeight: FontWeight.w800)),
                      Text(performance,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: mutedText,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: const Color(0xFFEAE5F5),
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Flexible(
                child: _infoChip(Icons.signal_cellular_alt_rounded,
                    difficulty, difficultyColor,
                    difficultyColor.withValues(alpha: 0.13)),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: _infoChip(Icons.help_rounded, '$total Questions',
                    mutedText, const Color(0xFFF0EBFF)),
              ),
              const Spacer(),
              InkWell(
                onTap: () => _openAttempt(context, data),
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 3, vertical: 7),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('View Review',
                          style: TextStyle(
                              color: primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w800)),
                      Icon(Icons.chevron_right_rounded,
                          color: primary, size: 19),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Delete attempt',
                visualDensity: VisualDensity.compact,
                constraints:
                const BoxConstraints(minWidth: 30, minHeight: 30),
                padding: EdgeInsets.zero,
                onPressed: () =>
                    _deleteAttempt(context, document.id),
                icon: const Icon(Icons.delete_outline_rounded,
                    color: Colors.redAccent, size: 19),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(bool passed, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.13),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(passed ? Icons.check_circle_rounded : Icons.error_rounded,
            color: color, size: 12),
        const SizedBox(width: 3),
        Text(passed ? 'Passed' : 'Needs Improvement',
            style: TextStyle(
                color: color,
                fontSize: 9,
                fontWeight: FontWeight.w800)),
      ],
    ),
  );

  Widget _infoChip(
      IconData icon, String label, Color color, Color background) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
            color: background, borderRadius: BorderRadius.circular(20)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );

  Widget _buildEmptyState() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: const Color(0xFFF0ECFF),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Icon(Icons.history_rounded,
              size: 42, color: primary),
        ),
        const SizedBox(height: 16),
        const Text('No Quiz History Yet',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: darkText)),
        const SizedBox(height: 7),
        const Text('Complete a quiz to see your attempts here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: mutedText, fontSize: 12)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        backgroundColor: background,
        body: Center(
            child: Text('Please log in to view your quiz history.')),
      );
    }

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('QuizResults')
              .where('userId', isEqualTo: user.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(color: primary));
            }

            if (snapshot.hasError) {
              return const Center(
                  child: Text('Unable to load quiz history.'));
            }

            final documents = [...?snapshot.data?.docs];

            documents.sort((a, b) {
              final aDate = a.data()['createdAt'] as Timestamp?;
              final bDate = b.data()['createdAt'] as Timestamp?;
              if (aDate == null && bDate == null) return 0;
              if (aDate == null) return 1;
              if (bDate == null) return -1;
              return bDate.compareTo(aDate);
            });

            double totalPercentage = 0;
            int validAttempts = 0;

            for (final doc in documents) {
              final data = doc.data();
              final score = (data['score'] as num?)?.toDouble() ?? 0;
              final total =
                  (data['totalQuestions'] as num?)?.toDouble() ?? 0;

              if (total > 0) {
                totalPercentage += score / total * 100;
                validAttempts++;
              }
            }

            final average = validAttempts == 0
                ? 0.0
                : totalPercentage / validAttempts;

            return ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
              children: [
                _buildPageTitle(),
                _buildOverviewCard(documents.length, average),
                const SizedBox(height: 22),
                _buildRecentHeading(),
                const SizedBox(height: 12),
                if (documents.isEmpty)
                  _buildEmptyState()
                else
                  ...documents.map((doc) => _buildAttemptCard(context, doc)),
                const SizedBox(height: 4),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 16, color: mutedText),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Your quiz history is saved for future reference.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: mutedText, fontSize: 10),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
