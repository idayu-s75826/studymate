
import 'package:flutter/material.dart';

import '../data/quiz_questions.dart';
import '../services/quiz_ai_service.dart';
import '../widgets/studymate_logo.dart';
import 'quiz_questions_screen.dart';

class QuizGenerationScreen extends StatefulWidget {
  final String subjectCode;
  final String subjectName;
  final String source;
  final String difficulty;
  final int questionCount;
  final String? studyContent;
  final String? pdfFileName;

  const QuizGenerationScreen({
    super.key,
    required this.subjectCode,
    required this.subjectName,
    required this.source,
    required this.difficulty,
    required this.questionCount,
    this.studyContent,
    this.pdfFileName,
  });

  static const Color primary = Color(0xFF7656D6);
  static const Color background = Color(0xFFF8F6FF);
  static const Color darkText = Color(0xFF292342);

  @override
  State<QuizGenerationScreen> createState() =>
      _QuizGenerationScreenState();
}

class _QuizGenerationScreenState extends State<QuizGenerationScreen> {
  final QuizAIService _quizAIService = QuizAIService();
  bool _isGenerating = false;

  String get sourceLabel {
    switch (widget.source) {
      case 'pdf':
        return 'Uploaded PDF notes';
      case 'text':
        return 'Entered study notes';
      default:
        return 'General subject knowledge';
    }
  }

  Future<void> _generateQuiz() async {
    if (_isGenerating) return;

    setState(() => _isGenerating = true);

    try {
      final List<QuizQuestion> generatedQuestions =
      await _quizAIService.generateQuestions(
        subjectCode: widget.subjectCode,
        subjectName: widget.subjectName,
        difficulty: widget.difficulty,
        questionCount: widget.questionCount,
        studyContent:
        widget.source == 'general' ? null : widget.studyContent,
      );

      if (!mounted) return;

      if (generatedQuestions.isEmpty) {
        throw Exception('No questions were generated. Please try again.');
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => QuizQuestionsScreen(
            subjectCode: widget.subjectCode,
            subjectName: widget.subjectName,
            generatedQuestions: generatedQuestions,
            difficulty: widget.difficulty,
            source: widget.source,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Unable to generate the quiz. '
                  '${error.toString().replaceFirst('Exception: ', '')}',
            ),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 5),
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = widget.studyContent?.trim() ?? '';
    final contentPreview = content.length > 700
        ? '${content.substring(0, 700)}...'
        : content;

    return Scaffold(
      backgroundColor: QuizGenerationScreen.background,
      appBar: AppBar(
        backgroundColor: QuizGenerationScreen.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: QuizGenerationScreen.darkText,
          ),
          onPressed:
          _isGenerating ? null : () => Navigator.pop(context),
        ),
        title: const Text(
          'Quiz Preparation',
          style: TextStyle(
            color: QuizGenerationScreen.darkText,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const Center(child: StudyMateLogo(size: 58)),
            const SizedBox(height: 17),
            const Text(
              'Your Quiz Is Almost Ready',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: QuizGenerationScreen.darkText,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Review your selected quiz settings before generating questions.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 24),
            _sectionCard(
              title: 'Quiz Settings',
              icon: Icons.tune_rounded,
              children: [
                _detailRow(
                  'Subject',
                  '${widget.subjectCode.isEmpty ? '' : '${widget.subjectCode} • '}${widget.subjectName}',
                ),
                _detailRow('Question source', sourceLabel),
                _detailRow('Difficulty', widget.difficulty),
                _detailRow(
                  'Number of questions',
                  '${widget.questionCount}',
                ),
              ],
            ),
            const SizedBox(height: 14),
            _sectionCard(
              title: 'Study Material',
              icon: Icons.menu_book_rounded,
              children: [
                if (widget.source == 'general')
                  const Text(
                    'Questions will be prepared using general knowledge related to the selected subject.',
                    style: TextStyle(
                      color: QuizGenerationScreen.darkText,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  )
                else ...[
                  if (widget.pdfFileName != null)
                    _detailRow('PDF file', widget.pdfFileName!),
                  _detailRow(
                    'Extracted / entered text',
                    '${content.length} characters',
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: QuizGenerationScreen.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      contentPreview,
                      style: const TextStyle(
                        color: QuizGenerationScreen.darkText,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: const Color(0xFFEEE9FF),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    color: QuizGenerationScreen.primary,
                    size: 19,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      _isGenerating
                          ? 'Gemini is preparing your questions. This may take a little while. Please keep the app open.'
                          : 'StudyMate AI will generate ${widget.questionCount} multiple-choice questions based on your selected subject and study source.',
                      style: const TextStyle(
                        color: QuizGenerationScreen.darkText,
                        fontSize: 12,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 53,
              child: ElevatedButton.icon(
                onPressed: _isGenerating ? null : _generateQuiz,
                icon: _isGenerating
                    ? const SizedBox(
                  width: 19,
                  height: 19,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor:
                    AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                    : const Icon(Icons.auto_awesome_rounded),
                label: Text(
                  _isGenerating
                      ? 'Generating Questions...'
                      : 'Generate Quiz',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: QuizGenerationScreen.primary,
                  disabledBackgroundColor:
                  QuizGenerationScreen.primary.withValues(alpha: 0.65),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3DDF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: QuizGenerationScreen.primary, size: 19),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: QuizGenerationScreen.darkText,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          ...children,
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: QuizGenerationScreen.darkText,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
