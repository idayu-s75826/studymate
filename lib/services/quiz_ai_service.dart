import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';

import '../data/quiz_questions.dart';

class QuizAIService {
  final GenerativeModel _model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-4-hydrogen',
    generationConfig: GenerationConfig(
      thinkingConfig: ThinkingConfig.withThinkingLevel(
        ThinkingLevel.low,
      ),
    ),
  );

  Future<List<QuizQuestion>> generateQuestions({
    required String subjectCode,
    required String subjectName,
    required String difficulty,
    required int questionCount,
    String? studyContent,
  }) async {
    final sourceInstruction = studyContent == null || studyContent.trim().isEmpty
        ? 'Create questions using reliable general academic knowledge about the subject.'
        : 'Create questions based ONLY on the study material provided below. Do not introduce facts that are not supported by the material.';

    final prompt = '''
You are an academic quiz generator for university students.

Generate exactly $questionCount multiple-choice questions.
Subject: $subjectName
Subject code: $subjectCode
Difficulty: $difficulty

$sourceInstruction

Requirements:
- Every question must have exactly four answer options.
- There must be exactly one correct answer per question.
- correctAnswer must be the zero-based index (0, 1, 2, or 3) of the correct option.
- Provide a short, clear explanation of why the correct answer is right.
- Avoid duplicate or ambiguous questions.
- Match the requested difficulty.
- Return valid JSON only. Do not include Markdown fences or additional text.

Required JSON format:
{
  "questions": [
    {
      "question": "Question text",
      "options": ["Option A", "Option B", "Option C", "Option D"],
      "correctAnswer": 0,
      "explanation": "Explanation of the correct answer."
    }
  ]
}

${studyContent == null || studyContent.trim().isEmpty ? '' : 'STUDY MATERIAL:\n${studyContent.trim()}'}
''';

    final response = await _model.generateContent([Content.text(prompt)]);
    final responseText = response.text;

    if (responseText == null || responseText.trim().isEmpty) {
      throw Exception('The AI did not return any questions. Please try again.');
    }

    try {
      var cleaned = responseText.trim();
      if (cleaned.startsWith('```')) {
        cleaned = cleaned.replaceFirst(RegExp(r'^```(?:json)?\s*'), '');
        cleaned = cleaned.replaceFirst(RegExp(r'\s*```$'), '');
      }

      final decoded = jsonDecode(cleaned) as Map<String, dynamic>;
      final rawQuestions = decoded['questions'];

      if (rawQuestions is! List || rawQuestions.length != questionCount) {
        throw const FormatException('The generated question count is incorrect.');
      }

      final questions = rawQuestions.map<QuizQuestion>((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('A generated question has an invalid format.');
        }

        final question = item['question'];
        final options = item['options'];
        final correctAnswer = item['correctAnswer'];
        final explanation = item['explanation'];

        if (question is! String ||
            options is! List ||
            options.length != 4 ||
            options.any((option) => option is! String) ||
            correctAnswer is! int ||
            correctAnswer < 0 ||
            correctAnswer > 3 ||
            explanation is! String) {
          throw const FormatException('A generated question is missing valid details.');
        }

        return QuizQuestion(
          question: question,
          options: List<String>.from(options),
          correctAnswer: correctAnswer,
          explanation: explanation,
        );
      }).toList();

      return questions;
    } on FormatException {
      throw Exception('The AI returned questions in an unexpected format. Please try again.');
    } on TypeError {
      throw Exception('The AI returned incomplete question data. Please try again.');
    }
  }
}
