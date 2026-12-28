
import 'package:flutter/material.dart';
import '../widgets/studymate_logo.dart';
import 'quiz_questions_screen.dart';

class QuizSelectionScreen extends StatefulWidget {
  const QuizSelectionScreen({super.key});

  @override
  State<QuizSelectionScreen> createState() =>
      _QuizSelectionScreenState();
}

class _QuizSelectionScreenState extends State<QuizSelectionScreen> {
  String? selectedSubject;

  final List<Map<String, dynamic>> subjects = [
    {
      'code': 'CSM3114',
      'name': 'Framework Based Mobile Application Development',
      'questions': 10,
      'icon': Icons.phone_android_rounded,
    },
    {
      'code': 'CSM3103',
      'name': 'Front-End Development',
      'questions': 10,
      'icon': Icons.web_rounded,
    },
    {
      'code': 'CSF3253',
      'name': 'Intelligent Systems',
      'questions': 10,
      'icon': Icons.psychology_rounded,
    },
    {
      'code': 'CSM3226',
      'name': 'Mobile Application Development',
      'questions': 10,
      'icon': Icons.code_rounded,
    },
  ];

  static const Color primaryColor = Color(0xFF7667D8);
  static const Color backgroundColor = Color(0xFFF8F7FF);
  static const Color textColor = Color(0xFF292642);

  void _startQuiz() {
    if (selectedSubject == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a subject first.'),
        ),
      );
      return;
    }

    final selected = subjects.firstWhere(
          (subject) => subject['code'] == selectedSubject,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuizQuestionsScreen(
          subjectCode: selected['code'],
          subjectName: selected['name'],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 16,
          ),
          children: [
            const Center(
              child: StudyMateLogo(size: 65),
            ),

            const SizedBox(height: 22),

            const Text(
              'Test Your Knowledge!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Choose a subject to start your revision quiz.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Select Subject',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),

            const SizedBox(height: 14),

            ...subjects.map((subject) {
              final isSelected =
                  selectedSubject == subject['code'];

              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedSubject = subject['code'];
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? primaryColor
                          : const Color(0xFFE8E5F5),
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0EDFF),
                          borderRadius:
                          BorderRadius.circular(13),
                        ),
                        child: Icon(
                          subject['icon'],
                          color: primaryColor,
                          size: 25,
                        ),
                      ),

                      const SizedBox(width: 13),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              subject['code'],
                              style: const TextStyle(
                                fontSize: 12,
                                color: primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              subject['name'],
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: textColor,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              '${subject['questions']} Questions',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Icon(
                        isSelected
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        color: isSelected
                            ? primaryColor
                            : Colors.grey.shade400,
                        size: 23,
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _startQuiz,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Start Quiz',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
