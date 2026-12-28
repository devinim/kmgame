import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_oyunu/data/datasources/sqlite_database_helper.dart';
import 'package:kelime_oyunu/data/repositories/sqlite_question_repository.dart';

void main() {
  test('SqliteQuestionRepository loads 14 ordered valid questions from 4 to 10 letters', () async {
    final dbPath = File('assets/data/kelime_oyunu.sqlite').absolute.path;
    final helper = SqliteDatabaseHelper(
      explicitDatabasePath: dbPath,
    );
    final repo = SqliteQuestionRepository(helper);

    try {
      final questions = await repo.fetchSessionQuestions();
      expect(questions.length, 14);
      expect(
        questions.map((q) => q.letterCount).toList(),
        equals([4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10]),
      );

      for (final q in questions) {
        expect(q.normalizedAnswer.runes.length, equals(q.letterCount));
        expect(q.question.trim(), isNotEmpty);
      }

      final totalCount = await repo.fetchTotalQuestionCount();
      expect(totalCount, greaterThan(5000));
    } finally {
      await helper.close();
    }
  });
}
