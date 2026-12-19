import 'package:flutter/material.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/widgets/us_states_quiz_page_state.dart';

class USStatesQuizPage extends StatefulWidget {
  final AppLanguage language;
  final QuizSetup setup;
  const USStatesQuizPage({
    super.key,
    required this.language,
    this.setup = const QuizSetup.all(),
  });

  @override
  State<USStatesQuizPage> createState() => USStatesQuizPageState();
}
