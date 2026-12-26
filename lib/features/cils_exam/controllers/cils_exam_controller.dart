import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../data/cils_dummy_data.dart';

/// Access level shown on the CILS screens.
enum CilsTier { free, limitReached, pro }

/// Which results design is shown after an attempt.
enum CilsResultState { pending, passed, failed }

/// UI-only state for the CILS A2 Exam Experience. Everything is dummy data:
/// no network calls, purchases, timers or real scoring.
class CilsExamController extends GetxController {
  // Access ----------------------------------------------------------------
  final Rx<CilsTier> tier = CilsTier.free.obs;
  final RxInt freeUsed = CilsDummyData.freeUsed.obs;

  int get freeLimit => CilsDummyData.freeLimit;
  int get freeLeft => (freeLimit - freeUsed.value).clamp(0, freeLimit);
  bool get isPro => tier.value == CilsTier.pro;
  bool get locked => tier.value == CilsTier.limitReached;

  /// Demo helper: tapping the attempts card cycles free → limit → free so
  /// both designs can be reviewed.
  void toggleTierDemo() {
    if (isPro) return;
    if (locked) {
      tier.value = CilsTier.free;
      freeUsed.value = CilsDummyData.freeUsed;
    } else {
      tier.value = CilsTier.limitReached;
      freeUsed.value = freeLimit;
    }
  }

  // Pro Pass --------------------------------------------------------------
  final RxInt credits = 5.obs;
  final RxInt payMethod = 0.obs;

  static const double unitPrice = 3.598;
  static const double listPrice = 4.99;

  double get price => credits.value * unitPrice;
  double get fullPrice => credits.value * listPrice;

  void setCredits(int value) => credits.value = value.clamp(1, 50);

  void openPackages() => Get.toNamed<void>(AppRoutes.cilsPackages);

  void openCheckout() => Get.toNamed<void>(AppRoutes.cilsCheckout);

  void completePurchase() {
    tier.value = CilsTier.pro;
    Get.until((route) => route.settings.name == AppRoutes.cilsExam);
    Get.snackbar(
      'CILS Pro Pass active',
      '${credits.value} CILS checks added · credits never expire.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void restorePurchases() => Get.snackbar(
    'Restore purchases',
    'No previous CILS Pro Pass found on this account.',
    snackPosition: SnackPosition.BOTTOM,
  );

  // Exam centre -----------------------------------------------------------
  final RxBool fullSimulation = true.obs;
  final RxBool compactTiming = false.obs;
  final RxInt tipsStep = 0.obs;
  final RxBool bengali = false.obs;

  void openCenter() => Get.toNamed<void>(AppRoutes.cilsCenter);

  void openHistory() => Get.toNamed<void>(AppRoutes.cilsHistory);

  // Runner ----------------------------------------------------------------
  final RxInt section = 0.obs;
  final RxInt part = 0.obs;

  /// Chosen option per question, keyed by `section-part-question`.
  final RxMap<String, int> answers = <String, int>{}.obs;

  /// Reading cloze: gap number → word.
  final RxMap<int, String> gaps = <int, String>{
    1: 'controllano',
    2: 'leggere',
  }.obs;
  final RxInt activeGap = 3.obs;

  final RxInt imageChoice = 0.obs;
  final RxInt messageIndex = 0.obs;
  final RxString description =
      (''
              'Nella prima immagine vedo un ragazzo che lavora in una pizzeria '
              'tradizionale. Sta mettendo una pizza nel forno a legna con')
          .obs;
  final RxList<String> replies = <String>[
    'Ciao! Grazie per l’invito, vengo volentieri sabato sera. Preferisco la '
        'pasta al pomodoro e posso portare un dolce.',
    '',
    '',
  ].obs;

  final RxInt situation = (-1).obs;
  final RxInt topic = (-1).obs;
  final RxBool dialogStarted = false.obs;

  CilsSection get currentSection => CilsDummyData.sections[section.value];
  bool get isLastSection => section.value == CilsDummyData.sections.length - 1;
  bool get isLastPart => part.value == 1;

  String key(int q) => '${section.value}-${part.value}-$q';

  void answer(int q, int option) => answers[key(q)] = option;

  int? answerOf(int q) => answers[key(q)];

  /// Answered count for the current part (used by the "x risposte su y" row).
  int answeredIn(int total) =>
      List<int>.generate(total, (int i) => i).where((int i) {
        return answers.containsKey(key(i));
      }).length;

  void startExam({int from = 0}) {
    section.value = from;
    part.value = 0;
    situation.value = -1;
    topic.value = -1;
    dialogStarted.value = false;
    Get.toNamed<void>(AppRoutes.cilsRunner);
  }

  void setPart(int value) => part.value = value;

  void fillGap(String word) {
    gaps[activeGap.value] = word;
    final int next = List<int>.generate(
      6,
      (int i) => i + 1,
    ).firstWhere((int g) => !gaps.containsKey(g), orElse: () => 0);
    if (next != 0) activeGap.value = next;
  }

  void clearGap(int gap) {
    gaps.remove(gap);
    activeGap.value = gap;
  }

  void setReply(String text) => replies[messageIndex.value] = text;

  int wordCount(String text) =>
      text.trim().isEmpty ? 0 : text.trim().split(RegExp(r'\s+')).length;

  /// Moves on to the next section after the transition checkpoint.
  void nextSection() {
    if (isLastSection) return finishExam();
    section.value++;
    part.value = 0;
  }

  void finishExam() {
    resultState.value = CilsResultState.pending;
    if (!isPro && freeUsed.value < freeLimit) freeUsed.value++;
    Get.offNamed<void>(AppRoutes.cilsResults);
  }

  // Results ---------------------------------------------------------------
  final Rx<CilsResultState> resultState = CilsResultState.pending.obs;
  final RxSet<int> expanded = <int>{}.obs;

  /// Demo helper behind the refresh button: pending → passed → failed.
  void cycleResults() {
    expanded.clear();
    resultState.value = switch (resultState.value) {
      CilsResultState.pending => CilsResultState.passed,
      CilsResultState.passed => CilsResultState.failed,
      CilsResultState.failed => CilsResultState.pending,
    };
    if (resultState.value == CilsResultState.failed) expanded.add(0);
  }

  void toggleExpanded(int i) =>
      expanded.contains(i) ? expanded.remove(i) : expanded.add(i);

  void backToCenter() {
    Get.until(
      (route) =>
          route.settings.name == AppRoutes.cilsCenter ||
          route.settings.name == AppRoutes.cilsExam ||
          route.isFirst,
    );
  }
}
