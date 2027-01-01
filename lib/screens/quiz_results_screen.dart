
import 'package:flutter/material.dart';

import '../data/quiz_questions.dart';
import '../services/quiz_history_service.dart';
import '../widgets/studymate_logo.dart';
import 'dashboard_screen.dart';
import 'quiz_questions_screen.dart';

class QuizResultsScreen extends StatefulWidget {
  const QuizResultsScreen({super.key});

  @override
  State<QuizResultsScreen> createState() => _QuizResultsScreenState();
}

class _QuizResultsScreenState extends State<QuizResultsScreen> {
  static const Color primary = Color(0xFF7656D6);
  static const Color background = Color(0xFFF8F6FF);
  static const Color darkText = Color(0xFF292342);
  static const Color success = Color(0xFF42B883);
  static const Color error = Color(0xFFE56B75);

  final QuizHistoryService _historyService = QuizHistoryService();

  bool _hasProcessedAttempt = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_hasProcessedAttempt) {
      _hasProcessedAttempt = true;

      final arguments =
      ModalRoute.of(context)!.settings.arguments
      as Map<String, dynamic>;

      _saveQuizAttempt(arguments);
    }
  }

  Future<void> _saveQuizAttempt(
      Map<String, dynamic> arguments,
      ) async {
    if (arguments['isHistoryReview'] == true) return;

    try {
      final String subjectCode =
          arguments['subjectCode'] ?? '';

      final String subjectName =
          arguments['subjectName'] ?? 'Unknown Subject';

      final int score = arguments['score'] ?? 0;

      final int totalQuestions =
          arguments['totalQuestions'] ?? 0;

      final List<QuizQuestion> questions =
      List<QuizQuestion>.from(arguments['questions']);

      final List<int?> userAnswers =
      List<int?>.from(arguments['userAnswers']);

      final double percentage = totalQuestions == 0
          ? 0
          : (score / totalQuestions) * 100;

      await _historyService.saveQuizAttempt(
        subjectCode: subjectCode,
        subjectName: subjectName,
        score: score,
        totalQuestions: totalQuestions,
        percentage: percentage,
        questions: questions,
        userAnswers: userAnswers,
        difficulty: arguments['difficulty'] ?? 'Not specified',
        source: arguments['source'] ?? 'General Quiz',
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to save quiz history. Please check your connection and try again.',
          ),
        ),
      );
    }
  }

  void _retakeQuiz(
      Map<String, dynamic> arguments,
      List<QuizQuestion> questions,
      ) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => QuizQuestionsScreen(
          subjectCode: arguments['subjectCode'] ?? '',
          subjectName:
          arguments['subjectName'] ?? 'Unknown Subject',
          generatedQuestions: questions,
          difficulty:
          arguments['difficulty'] ?? 'Not specified',
          source: arguments['source'] ?? 'General Quiz',
        ),
      ),
    );
  }

  void _backToDashboard() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const DashboardScreen(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final arguments =
    ModalRoute.of(context)!.settings.arguments
    as Map<String, dynamic>;

    final String subjectName =
        arguments['subjectName'] ?? 'Unknown Subject';

    final int score = arguments['score'] ?? 0;

    final int totalQuestions =
        arguments['totalQuestions'] ?? 0;

    final List<QuizQuestion> questions =
    List<QuizQuestion>.from(arguments['questions']);

    final List<int?> userAnswers =
    List<int?>.from(arguments['userAnswers']);

    final double percentage = totalQuestions == 0
        ? 0
        : (score / totalQuestions) * 100;

    final bool passed = percentage >= 50;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Quiz Results',
          style: TextStyle(
            color: darkText,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Center(
              child: StudyMateLogo(size: 75),
            ),

            const SizedBox(height: 20),

            Center(
              child: Text(
                passed ? 'Great Job!' : 'Keep Practising!',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: darkText,
                ),
              ),
            ),

            const SizedBox(height: 8),

            Center(
              child: Text(
                subjectName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ),

            const SizedBox(height: 25),

            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: primary.withOpacity(0.08),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    '$score / $totalQuestions',
                    style: const TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'Your Score',
                    style: TextStyle(
                      color: darkText,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    '${percentage.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: passed ? success : error,
                    ),
                  ),

                  const SizedBox(height: 15),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: totalQuestions == 0
                          ? 0
                          : score / totalQuestions,
                      minHeight: 12,
                      backgroundColor:
                      const Color(0xFFEEE9FF),
                      valueColor:
                      const AlwaysStoppedAnimation<Color>(
                        primary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceAround,
                    children: [
                      _scoreItem(
                        '$score',
                        'Correct',
                        success,
                      ),
                      _scoreItem(
                        '${totalQuestions - score}',
                        'Incorrect',
                        error,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Answer Review',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkText,
              ),
            ),

            const SizedBox(height: 12),

            ...List.generate(questions.length, (index) {
              final question = questions[index];

              final selected = index < userAnswers.length
                  ? userAnswers[index]
                  : null;

              final correct = question.correctAnswer;

              final isCorrect = selected == correct;

              final String selectedText =
              selected != null &&
                  selected >= 0 &&
                  selected < question.options.length
                  ? question.options[selected]
                  : 'Not answered';

              final String correctText =
              correct >= 0 &&
                  correct < question.options.length
                  ? question.options[correct]
                  : 'Unavailable';

              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isCorrect
                        ? success.withOpacity(0.35)
                        : error.withOpacity(0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Question ${index + 1}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: darkText,
                            ),
                          ),
                        ),
                        Icon(
                          isCorrect
                              ? Icons.check_circle
                              : Icons.cancel,
                          color: isCorrect ? success : error,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isCorrect ? 'Correct' : 'Incorrect',
                          style: TextStyle(
                            color: isCorrect ? success : error,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Text(
                      question.question,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: darkText,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Your answer: $selectedText',
                      style: TextStyle(
                        color: isCorrect ? success : error,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Correct answer: $correctText',
                      style: const TextStyle(
                        color: success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Explanation: ${question.explanation}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: darkText,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: questions.isEmpty
                    ? null
                    : () => _retakeQuiz(arguments, questions),
                icon: const Icon(Icons.refresh),
                label: const Text(
                  'Retake Quiz',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                onPressed: _backToDashboard,
                style: OutlinedButton.styleFrom(
                  foregroundColor: primary,
                  side: const BorderSide(color: primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Back to Dashboard',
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

  Widget _scoreItem(
      String value,
      String label,
      Color color,
      ) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
