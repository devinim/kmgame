import '../entities/question.dart';

/// Data access contract for loading a Kelime Oyunu session.
abstract class QuestionRepository {
  /// Returns 14 randomized questions ordered from 4 letters up to 10 letters
  /// (2 questions per letter count).
  Future<List<Question>> fetchSessionQuestions();
}
