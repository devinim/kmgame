import 'dart:math';

import '../utils/turkish_text.dart';

/// Witty feedback shown when the guess is off by exactly one letter.
const List<String> oneLetterOffMessages = <String>[
  'Ahh be tosunum, ulan o muydu ö müydü',
  'Abi ben hep duydum hiç görmedim ki kelimeyi',
  'Hep bunda takılıyosun zaten.',
  'Sana bu yaklaşımından ötürü yarım puan veriyorum. Şaka. Vermiyorum bişi. Yanlış.',
];

/// Witty feedback occasionally shown for general wrong answers.
const List<String> generalWittyMessages = <String>[
  'Ne alaka şimdi?',
  'İşkembe-i kübradan sallama.',
  'Yok bu değil diğeri diğeri.',
  'Türkçe hocanı arıyorum, kaçtı lan numarası.',
  '3000 puan veriyim sulh yoluyla git.',
  'Uygulamayı kapatıyorum, ben bu cehaletle baş edemem.',
  'Böyle cahillik görmedim.',
  'Gözlüksüz bakıyorum hala cahilsin.',
  'Peki nelerden hoşlanırsınız? Şaka şaka. Yanlış cevap.',
  'Zor kelime. Haklısın. Acık daha düşün. Korkma, ağrımaz başın.',
  'Olmadı olmadı gitti.',
  'Pil ısındı, kapatsan mı artık?',
  'O değil de, bi İlhan İrem vardı ne oldu o?',
  'Bu kelime bilgisi ile nasıl cümle kuruyorsun kuzum?',
];

/// Default plain message for wrong answers (~65% of general wrong guesses).
const String defaultWrongAnswerMessage = 'Yanlış Cevap';

/// Picks an appropriate wrong-answer message based on Turkish-normalized
/// Levenshtein distance between [userInput] and [correctAnswer].
String pickWrongAnswerMessage({
  required String userInput,
  required String correctAnswer,
  required Random random,
}) {
  final normInput = normalizeAnswer(userInput);
  final normAnswer = normalizeAnswer(correctAnswer);

  if (levenshteinDistance(normInput, normAnswer) == 1) {
    return oneLetterOffMessages[random.nextInt(oneLetterOffMessages.length)];
  }

  // 65% probability plain message, 35% probability witty message.
  if (random.nextDouble() < 0.65) {
    return defaultWrongAnswerMessage;
  }

  return generalWittyMessages[random.nextInt(generalWittyMessages.length)];
}
