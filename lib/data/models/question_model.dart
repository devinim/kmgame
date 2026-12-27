import '../../domain/entities/question.dart';

/// SQLite mapping model for [Question].
class QuestionModel extends Question {
  const QuestionModel({
    required super.id,
    required super.letterCount,
    required super.wordCount,
    required super.question,
    required super.answer,
    super.origin,
    super.endsWithInfinitive = false,
    super.endsWithPreposition = false,
    super.extraHint,
  });

  factory QuestionModel.fromMap(Map<String, Object?> map) {
    return QuestionModel(
      id: (map['id'] as num).toInt(),
      letterCount: (map['letter_count'] as num).toInt(),
      wordCount: (map['word_count'] as num?)?.toInt() ?? 1,
      question: map['question'] as String,
      answer: map['answer'] as String,
      origin: map['origin'] as String?,
      endsWithInfinitive: ((map['ends_with_infinitive'] as num?)?.toInt() ?? 0) == 1,
      endsWithPreposition: ((map['ends_with_preposition'] as num?)?.toInt() ?? 0) == 1,
      extraHint: map['extra_hint'] as String?,
    );
  }
}
