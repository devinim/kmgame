import '../../core/constants/game_constants.dart';
import '../../core/utils/turkish_text.dart';
import '../../domain/entities/question.dart';
import '../../domain/repositories/question_repository.dart';
import '../datasources/sqlite_database_helper.dart';
import '../models/question_model.dart';

/// Loads randomized 14-question sessions from the local SQLite database.
class SqliteQuestionRepository implements QuestionRepository {
  SqliteQuestionRepository(this._databaseHelper);

  final SqliteDatabaseHelper _databaseHelper;

  @override
  Future<List<Question>> fetchSessionQuestions() async {
    final db = await _databaseHelper.database;
    final sessionQuestions = <Question>[];

    for (var letterCount = GameConstants.minLetterCount;
        letterCount <= GameConstants.maxLetterCount;
        letterCount++) {
      final rows = await db.rawQuery(
        '''
        SELECT id, letter_count, word_count, question, answer, origin,
               ends_with_infinitive, ends_with_preposition, extra_hint
        FROM questions
        WHERE letter_count = ?
          AND LENGTH(REPLACE(REPLACE(TRIM(answer), ' ', ''), '-', '')) = ?
        ORDER BY RANDOM()
        LIMIT 20
        ''',
        [letterCount, letterCount],
      );

      final valid = <Question>[];
      final seenNormalized = <String>{};

      for (final row in rows) {
        final question = QuestionModel.fromMap(row);
        final normalized = question.normalizedAnswer;
        if (normalized.runes.length == letterCount &&
            isValidTurkishWord(normalized) &&
            seenNormalized.add(normalized)) {
          valid.add(question);
          if (valid.length == GameConstants.questionsPerLetterCount) {
            break;
          }
        }
      }

      if (valid.length < GameConstants.questionsPerLetterCount) {
        throw StateError(
          '$letterCount harfli geçerli en az '
          '${GameConstants.questionsPerLetterCount} soru bulunamadı '
          '(bulunan: ${valid.length}).',
        );
      }

      sessionQuestions.addAll(valid);
    }

    return sessionQuestions;
  }

  @override
  Future<int> fetchTotalQuestionCount() async {
    final db = await _databaseHelper.database;
    final rows = await db.rawQuery(
      '''
      SELECT COUNT(*) AS cnt
      FROM questions
      WHERE letter_count BETWEEN ? AND ?
        AND LENGTH(REPLACE(REPLACE(TRIM(answer), ' ', ''), '-', '')) = letter_count
      ''',
      [GameConstants.minLetterCount, GameConstants.maxLetterCount],
    );
    if (rows.isEmpty) return 0;
    return (rows.first['cnt'] as num?)?.toInt() ?? 0;
  }
}
