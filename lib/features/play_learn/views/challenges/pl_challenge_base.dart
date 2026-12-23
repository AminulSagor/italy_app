import 'package:flutter/widgets.dart';

typedef PlAnswerCallback =
    void Function({required bool complete, required bool correct});

/// Contract shared by every challenge screen body.
///
/// [locked] becomes true once the learner presses the check button; the body
/// must then stop accepting input and reveal correct / incorrect styling.
abstract class PlChallengeBody<T> extends StatefulWidget {
  const PlChallengeBody({
    super.key,
    required this.challenge,
    required this.locked,
    required this.onAnswer,
  });

  final T challenge;
  final bool locked;
  final PlAnswerCallback onAnswer;
}
