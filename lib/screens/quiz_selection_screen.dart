
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/quiz_questions.dart';
import '../widgets/studymate_logo.dart';
import 'quiz_configuration_screen.dart';
import 'quiz_history_screen.dart';

class QuizSelectionScreen extends StatefulWidget {
  const QuizSelectionScreen({super.key});

  @override
  State<QuizSelectionScreen> createState() =>
      _QuizSelectionScreenState();
}

class _QuizSelectionScreenState
    extends State<QuizSelectionScreen> {
  String? selectedSubjectId;
  Map<String, dynamic>? selectedSubject;

  static const Color primaryColor = Color(0xFF7656D6);
  static const Color backgroundColor = Color(0xFFF8F6FF);
  static const Color textColor = Color(0xFF292342);

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  void _startQuiz() {
    if (selectedSubject == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a subject first.'),
        ),
      );
      return;
    }

    final subjectCode =
        selectedSubject!['subjectCode'] ?? '';
    final subjectName =
        selectedSubject!['subjectName'] ?? 'Unknown Subject';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizConfigurationScreen(
          subjectCode: subjectCode,
          subjectName: subjectName,
        ),
      ),
    );
  }

  void _openQuizHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const QuizHistoryScreen(),
      ),
    );
  }

  Widget _buildSubjectCard(
      String documentId,
      Map<String, dynamic> subject,
      ) {
    final isSelected = selectedSubjectId == documentId;

    final subjectCode = subject['subjectCode'] ?? '';
    final subjectName =
        subject['subjectName'] ?? 'Unknown Subject';

    final hasQuestions =
        QuizQuestionBank.questions[subjectCode]?.isNotEmpty ??
            false;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedSubjectId = documentId;
          selectedSubject = subject;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor.withOpacity(0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? primaryColor
                : Colors.grey.shade200,
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: primaryColor,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subjectName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subjectCode,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        hasQuestions
                            ? Icons.check_circle_rounded
                            : Icons.info_outline_rounded,
                        size: 13,
                        color: hasQuestions
                            ? Colors.green
                            : Colors.orange,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        hasQuestions
                            ? 'Ready for revision'
                            : 'Questions unavailable',
                        style: TextStyle(
                          fontSize: 11,
                          color: hasQuestions
                              ? Colors.green
                              : Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: isSelected
                  ? primaryColor
                  : Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _auth.currentUser;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: textColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Revision Quiz',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _openQuizHistory,
            icon: const Icon(
              Icons.history_rounded,
              color: primaryColor,
              size: 25,
            ),
            tooltip: 'Quiz History',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: currentUser == null
          ? const Center(
        child: Text('Please log in to continue.'),
      )
          : StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('Subjects')
            .where(
          'userId',
          isEqualTo: currentUser.uid,
        )
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Something went wrong. Please try again.',
              ),
            );
          }

          final subjectDocuments =
              snapshot.data?.docs ?? [];

          if (subjectDocuments.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 30),
                const Center(
                  child: StudyMateLogo(),
                ),
                const SizedBox(height: 30),
                const Text(
                  'No Subjects Found',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Add a subject first before starting your revision quiz.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 10),
              const Center(
                child: StudyMateLogo(),
              ),
              const SizedBox(height: 24),
              const Text(
                'Test Your Knowledge',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose a subject and start practising at your own pace.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Select Subject',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 14),
              ...subjectDocuments.map((document) {
                final subject =
                document.data() as Map<String, dynamic>;

                return _buildSubjectCard(
                  document.id,
                  subject,
                );
              }),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: selectedSubject == null
                      ? null
                      : _startQuiz,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    disabledBackgroundColor:
                    primaryColor.withOpacity(0.35),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Start Quiz',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}
