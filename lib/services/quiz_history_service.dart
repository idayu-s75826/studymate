
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../data/quiz_questions.dart';

class QuizHistoryService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String> saveQuizAttempt({
    required String subjectCode,
    required String subjectName,
    required int score,
    required int totalQuestions,
    required double percentage,
    required List<QuizQuestion> questions,
    required List<int?> userAnswers,
    String? difficulty,
    String? source,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please log in to save your quiz history.');
    }

    if (questions.length != userAnswers.length) {
      throw Exception('Quiz questions and answers do not match.');
    }

    final questionSnapshots = questions.map((question) {
      return {
        'question': question.question,
        'options': question.options,
        'correctAnswer': question.correctAnswer,
        'explanation': question.explanation,
      };
    }).toList();

    final document = await _firestore
        .collection('QuizResults')
        .add({
      'userId': user.uid,
      'subjectCode': subjectCode,
      'subjectName': subjectName,
      'score': score,
      'totalQuestions': totalQuestions,
      'percentage': percentage,
      'questions': questionSnapshots,
      'userAnswers': userAnswers,
      'difficulty': difficulty ?? 'Not specified',
      'source': source ?? 'General Quiz',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return document.id;
  }
}
