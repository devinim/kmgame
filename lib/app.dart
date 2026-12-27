import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'domain/repositories/question_repository.dart';
import 'presentation/controllers/game_controller.dart';
import 'presentation/screens/home_screen.dart';

/// Root application widget wiring theme and [GameController] provider.
class KelimeOyunuApp extends StatelessWidget {
  const KelimeOyunuApp({
    super.key,
    required this.questionRepository,
  });

  final QuestionRepository questionRepository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<GameController>(
      create: (_) => GameController(repository: questionRepository),
      child: MaterialApp(
        title: 'Kelime Oyunu',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
