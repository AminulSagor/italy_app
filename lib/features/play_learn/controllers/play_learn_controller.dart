import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../data/play_learn_dummy_data.dart';
import '../models/play_learn_models.dart';

enum PlTrailStatus { done, next, locked }

enum PlAnswerPhase { answering, correct, incorrect }

class PlTrailOutcome {
  const PlTrailOutcome({
    required this.skill,
    required this.passed,
    required this.correct,
    required this.total,
    required this.xp,
  });

  final PlSkill skill;
  final bool passed;
  final int correct;
  final int total;
  final int xp;
}

/// UI-only controller for Play & Learn. All state is in memory and seeded from
/// [PlayLearnDummyData]; no API calls are made.
class PlayLearnController extends GetxController {
  /// Order in which the milestone skill trail is walked.
  static const List<PlSkill> trailOrder = <PlSkill>[
    PlSkill.reading,
    PlSkill.listening,
    PlSkill.speaking,
    PlSkill.writing,
  ];

  final RxInt xp = PlayLearnDummyData.startingXp.obs;
  final RxInt streak = PlayLearnDummyData.streak.obs;

  final RxMap<PlSkill, PlTrailStatus> trail = <PlSkill, PlTrailStatus>{
    PlSkill.reading: PlTrailStatus.done,
    PlSkill.listening: PlTrailStatus.done,
    PlSkill.speaking: PlTrailStatus.next,
    PlSkill.writing: PlTrailStatus.locked,
  }.obs;

  /// Result of the most recently finished trail, shown as a popup on the
  /// milestone detail screen.
  final Rxn<PlTrailOutcome> lastOutcome = Rxn<PlTrailOutcome>();

  // --- session state -------------------------------------------------------

  final Rx<PlSkill> sessionSkill = PlSkill.listening.obs;
  final RxList<PlChallenge> sessionChallenges = <PlChallenge>[].obs;
  final RxInt index = 0.obs;
  final Rx<PlAnswerPhase> phase = PlAnswerPhase.answering.obs;
  final RxBool hasAnswer = false.obs;
  final RxList<PlChallengeResult> results = <PlChallengeResult>[].obs;

  bool _pendingCorrect = false;
  bool _isReviewRun = false;

  int get completedCount =>
      trail.values.where((PlTrailStatus s) => s == PlTrailStatus.done).length;

  PlSkill? get nextSkill {
    for (final PlSkill skill in trailOrder) {
      if (trail[skill] == PlTrailStatus.next) return skill;
    }
    return null;
  }

  PlChallenge get current => sessionChallenges[index.value];

  double get sessionProgress {
    if (sessionChallenges.isEmpty) return 0;
    final int answered =
        index.value + (phase.value == PlAnswerPhase.answering ? 0 : 1);
    return (answered / sessionChallenges.length).clamp(0.05, 1.0);
  }

  int get sessionCorrect =>
      results.where((PlChallengeResult r) => r.correct).length;

  int get sessionXp => results
      .where((PlChallengeResult r) => r.correct)
      .fold<int>(0, (int sum, PlChallengeResult r) => sum + r.challenge.xp);

  int get passMark => _isReviewRun
      ? sessionChallenges.length
      : PlayLearnDummyData.passMarkFor(sessionSkill.value);

  bool get sessionPassed => sessionCorrect >= passMark;

  // --- navigation ----------------------------------------------------------

  void openMilestone() => Get.toNamed<void>(AppRoutes.playLearnMilestone);

  void startSkill(PlSkill skill, {bool replaceCurrent = false}) {
    _startSession(
      skill,
      PlayLearnDummyData.challengesFor(skill),
      review: false,
    );
    if (replaceCurrent) {
      Get.offNamed<void>(AppRoutes.playLearnSession);
    } else {
      Get.toNamed<void>(AppRoutes.playLearnSession);
    }
  }

  void reviewMistakes() {
    final List<PlChallenge> wrong = results
        .where((PlChallengeResult r) => !r.correct)
        .map((PlChallengeResult r) => r.challenge)
        .toList();
    if (wrong.isEmpty) return;
    _startSession(sessionSkill.value, wrong, review: true);
    Get.offNamed<void>(AppRoutes.playLearnSession);
  }

  void _startSession(
    PlSkill skill,
    List<PlChallenge> challenges, {
    required bool review,
  }) {
    _isReviewRun = review;
    sessionSkill.value = skill;
    sessionChallenges.assignAll(challenges);
    results.clear();
    index.value = 0;
    _resetAnswer();
  }

  // --- answering -----------------------------------------------------------

  /// Called by challenge widgets whenever the learner's answer changes.
  void setAnswer({required bool complete, required bool correct}) {
    if (phase.value != PlAnswerPhase.answering) return;
    hasAnswer.value = complete;
    _pendingCorrect = complete && correct;
  }

  void check() {
    if (!hasAnswer.value || phase.value != PlAnswerPhase.answering) return;
    phase.value = _pendingCorrect
        ? PlAnswerPhase.correct
        : PlAnswerPhase.incorrect;
    results.add(
      PlChallengeResult(challenge: current, correct: _pendingCorrect),
    );
  }

  void continueNext() {
    if (index.value >= sessionChallenges.length - 1) {
      Get.offNamed<void>(AppRoutes.playLearnSummary);
      return;
    }
    index.value++;
    _resetAnswer();
  }

  void _resetAnswer() {
    phase.value = PlAnswerPhase.answering;
    hasAnswer.value = false;
    _pendingCorrect = false;
  }

  // --- summary -------------------------------------------------------------

  /// Leaves the summary screen and records the trail result.
  void finishTrail() {
    final PlSkill skill = sessionSkill.value;
    final bool passed = sessionPassed;
    if (passed) {
      xp.value += sessionXp;
      trail[skill] = PlTrailStatus.done;
      final int at = trailOrder.indexOf(skill);
      for (int i = at + 1; i < trailOrder.length; i++) {
        final PlSkill following = trailOrder[i];
        if (trail[following] != PlTrailStatus.done) {
          trail[following] = PlTrailStatus.next;
          break;
        }
      }
    }
    lastOutcome.value = PlTrailOutcome(
      skill: skill,
      passed: passed,
      correct: sessionCorrect,
      total: sessionChallenges.length,
      xp: sessionXp,
    );
    Get.back<void>();
  }

  void redoTrail() => startSkill(sessionSkill.value, replaceCurrent: true);

  void dismissOutcome() => lastOutcome.value = null;
}
