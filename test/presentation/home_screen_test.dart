import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_oyunu/core/theme/app_theme.dart';
import 'package:kelime_oyunu/domain/entities/question.dart';
import 'package:kelime_oyunu/domain/repositories/question_repository.dart';
import 'package:kelime_oyunu/presentation/controllers/game_controller.dart';
import 'package:kelime_oyunu/presentation/screens/home_screen.dart';
import 'package:provider/provider.dart';

class _CountRepo implements QuestionRepository {
  _CountRepo(this.count);
  final int count;

  @override
  Future<List<Question>> fetchSessionQuestions() async => const [];

  @override
  Future<int> fetchTotalQuestionCount() async => count;
}

void main() {
  testWidgets('HomeScreen displays total question count message', (tester) async {
    final controller = GameController(repository: _CountRepo(5901));
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<GameController>.value(
        value: controller,
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Bu versiyonda toplam 5901 soru var'),
      findsOneWidget,
    );
  });
}
