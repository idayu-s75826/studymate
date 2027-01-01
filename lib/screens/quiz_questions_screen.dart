
import 'package:flutter/material.dart';
import '../data/quiz_questions.dart';
import '../widgets/studymate_logo.dart';

class QuizQuestionsScreen extends StatefulWidget {
  final String subjectCode;
  final String subjectName;
  final List<QuizQuestion>? generatedQuestions;
  final String difficulty;
  final String source;

  const QuizQuestionsScreen({
    super.key,
    required this.subjectCode,
    required this.subjectName,
    this.generatedQuestions,
    this.difficulty = 'Not specified',
    this.source = 'General Quiz',
  });

  @override
  State<QuizQuestionsScreen> createState() =>
      _QuizQuestionsScreenState();
}

class _QuizQuestionsScreenState extends State<QuizQuestionsScreen> {
  final Color primary = const Color(0xFF7656D6);
  final Color background = const Color(0xFFF8F6FF);
  final Color darkText = const Color(0xFF292342);

  int currentQuestionIndex = 0;
  int? selectedAnswer;
  int score = 0;
  bool answerSubmitted = false;

  List<int?> userAnswers = [];

  late List<QuizQuestion> questions;

  @override
  void initState() {
    super.initState();

    questions = widget.generatedQuestions ??
        QuizQuestionBank.questions[widget.subjectCode] ??
        [];

    userAnswers = List<int?>.filled(questions.length, null);
  }

  void _selectAnswer(int index) {
    if (answerSubmitted) return;

    setState(() {
      selectedAnswer = index;
      answerSubmitted = true;

      userAnswers[currentQuestionIndex] = index;

      if (index == questions[currentQuestionIndex].correctAnswer) {
        score++;
      }
    });
  }

  void _nextQuestion() {
    if (currentQuestionIndex < questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
        selectedAnswer = null;
        answerSubmitted = false;
      });
    } else {
      Navigator.pushReplacementNamed(
        context,
        '/quiz-results',
        arguments: {
          'subjectCode': widget.subjectCode,
          'subjectName': widget.subjectName,
          'score': score,
          'totalQuestions': questions.length,
          'questions': questions,
          'userAnswers': userAnswers,
          'difficulty': widget.difficulty,
          'source': widget.source,
          'isHistoryReview': false,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (questions.isEmpty) {
      return Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          title: const Text('Quiz'),
          backgroundColor: background,
        ),
        body: const Center(
          child: Text('No questions available for this subject.'),
        ),
      );
    }

    final question = questions[currentQuestionIndex];
    final progress =
        (currentQuestionIndex + 1) / questions.length;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: darkText),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Revision Quiz',
          style: TextStyle(
            color: darkText,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            Center(
              child: StudyMateLogo(size: 55),
            ),
            const SizedBox(height: 18),

            Text(
              widget.subjectName,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: darkText,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 22),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Question ${currentQuestionIndex + 1}',
                  style: TextStyle(
                    color: darkText,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  '${currentQuestionIndex + 1} of ${questions.length}',
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 9,
                backgroundColor: const Color(0xFFEEE9FF),
                valueColor:
                AlwaysStoppedAnimation<Color>(primary),
              ),
            ),
            const SizedBox(height: 25),

            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.07),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Text(
                question.question,
                style: TextStyle(
                  color: darkText,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 22),

            Text(
              'Choose your answer',
              style: TextStyle(
                color: darkText,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),

            ...List.generate(question.options.length, (index) {
              final isSelected = selectedAnswer == index;
              final isCorrect =
                  index == question.correctAnswer;

              Color borderColor =
              const Color(0xFFE3DDF5);
              Color fillColor = Colors.white;
              Color textColor = darkText;
              IconData? trailingIcon;

              if (answerSubmitted && isCorrect) {
                borderColor = const Color(0xFF42B883);
                fillColor = const Color(0xFFEAF8F1);
                trailingIcon = Icons.check_circle_rounded;
              } else if (answerSubmitted && isSelected) {
                borderColor = Colors.redAccent;
                fillColor = const Color(0xFFFFEEEE);
                textColor = Colors.redAccent;
                trailingIcon = Icons.cancel_rounded;
              } else if (isSelected) {
                borderColor = primary;
                fillColor = const Color(0xFFEEE9FF);
              }

              return GestureDetector(
                onTap: () => _selectAnswer(index),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 17,
                  ),
                  decoration: BoxDecoration(
                    color: fillColor,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: borderColor,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: borderColor.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          String.fromCharCode(65 + index),
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Text(
                          question.options[index],
                          style: TextStyle(
                            color: textColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (trailingIcon != null)
                        Icon(
                          trailingIcon,
                          color: isCorrect
                              ? const Color(0xFF42B883)
                              : Colors.redAccent,
                        ),
                    ],
                  ),
                ),
              );
            }),

            if (answerSubmitted) ...[
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: selectedAnswer ==
                      question.correctAnswer
                      ? const Color(0xFFEAF8F1)
                      : const Color(0xFFFFF6E8),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedAnswer == question.correctAnswer
                          ? 'Correct Answer!'
                          : 'Incorrect Answer',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: selectedAnswer ==
                            question.correctAnswer
                            ? const Color(0xFF23865B)
                            : Colors.deepOrange,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      question.explanation,
                      style: TextStyle(
                        color: darkText,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 25),

            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed:
                answerSubmitted ? _nextQuestion : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  disabledBackgroundColor:
                  const Color(0xFFEEE9FF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  currentQuestionIndex == questions.length - 1
                      ? 'Finish Quiz'
                      : 'Next Question',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
