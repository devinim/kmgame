import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_oyunu/core/constants/error_messages.dart';
import 'package:kelime_oyunu/core/utils/turkish_text.dart';

void main() {
  group('Turkish text normalization', () {
    test('converts lowercase i to İ and ı to I', () {
      expect(toTurkishUpper('iı'), 'İI');
      expect(toTurkishUpper('istanbul'), 'İSTANBUL');
      expect(toTurkishUpper('ışık'), 'IŞIK');
      expect(toTurkishUpper('çğıöşü'), 'ÇĞIÖŞÜ');
    });

    test('normalizes multi-word and circumflex answers', () {
      expect(normalizeAnswer('Fıçı gibi'), 'FIÇIGİBİ');
      expect(normalizeAnswer('Go-kart'), 'GOKART');
      expect(normalizeAnswer('Rüzgâr'), 'RÜZGAR');
      expect(normalizeAnswer('İstikâmet'), 'İSTİKAMET');
    });

    test('computes Levenshtein distance properly on Turkish runes', () {
      expect(levenshteinDistance('GÖZLÜK', 'GÖZLÜK'), 0);
      expect(levenshteinDistance('GÖZLÜK', 'GOZLUK'), 2);
      expect(levenshteinDistance('İSTANBUL', 'ISTANBUL'), 1);
      expect(levenshteinDistance('SÜT', 'ŞÜT'), 1);
      expect(levenshteinDistance('KEDI', 'KEDİ'), 1);
      expect(levenshteinDistance('MAYO', 'MAY'), 1);
      expect(levenshteinDistance('MAYO', 'KALEM'), 4);
    });

    test('validates uppercase Turkish words', () {
      expect(isValidTurkishWord('FIÇIGİBİ'), isTrue);
      expect(isValidTurkishWord('GÖKYÜZÜ'), isTrue);
      expect(isValidTurkishWord('HELLO!'), isFalse);
      expect(isValidTurkishWord('1234'), isFalse);
      expect(isValidTurkishWord(''), isFalse);
    });
  });

  group('pickWrongAnswerMessage', () {
    test('returns one-letter-off message when Levenshtein distance is 1', () {
      final rng = Random(42);
      for (var i = 0; i < 20; i++) {
        final msg = pickWrongAnswerMessage(
          userInput: 'iştanbul',
          correctAnswer: 'İstanbul',
          random: rng,
        );
        expect(oneLetterOffMessages, contains(msg));
      }
    });

    test('returns plain or general witty message when distance > 1', () {
      final rng = Random(123);
      var plainCount = 0;
      var wittyCount = 0;

      for (var i = 0; i < 200; i++) {
        final msg = pickWrongAnswerMessage(
          userInput: 'KALEM',
          correctAnswer: 'MAYO',
          random: rng,
        );
        if (msg == defaultWrongAnswerMessage) {
          plainCount++;
        } else {
          expect(generalWittyMessages, contains(msg));
          wittyCount++;
        }
      }

      expect(plainCount, greaterThan(100));
      expect(wittyCount, greaterThan(40));
    });
  });
}
