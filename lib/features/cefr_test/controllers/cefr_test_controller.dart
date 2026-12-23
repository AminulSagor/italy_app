import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../data/cefr_dummy_data.dart';
import '../models/cefr_models.dart';

/// UI-only state for the CEFR Level Test flow. Everything is dummy data:
/// no network calls, purchases or real scoring.
class CefrTestController extends GetxController {
  // Trial & plan ------------------------------------------------------------
  final RxInt trialsUsed = CefrDummyData.trialsUsed.obs;
  final RxBool isPro = false.obs;
  final Rx<CefrBilling> billing = CefrBilling.monthly.obs;
  final RxString selectedPlanId = 'pro'.obs;
  final Rx<CefrPayMethod> payMethod = CefrPayMethod.card.obs;

  // Test session ------------------------------------------------------------
  final RxInt speakingIndex = 0.obs;
  final RxInt questionIndex = 0.obs;
  final RxBool questionComplete = false.obs;

  int get trialLimit => CefrDummyData.trialLimit;
  int get trialsLeft => (trialLimit - trialsUsed.value).clamp(0, trialLimit);
  bool get limitReached => !isPro.value && trialsLeft == 0;

  CefrPlan get selectedPlan => CefrDummyData.plans.firstWhere(
    (CefrPlan p) => p.id == selectedPlanId.value,
  );

  bool get quarterly => billing.value == CefrBilling.quarterly;

  double priceFor(CefrPlan plan) =>
      quarterly ? plan.quarterlyMonthlyPrice : plan.monthlyPrice;

  double get totalDue =>
      quarterly ? selectedPlan.quarterlyTotal : selectedPlan.monthlyPrice;

  List<CefrSpeakingPrompt> get speakingPrompts => CefrDummyData.speaking;
  List<CefrQuestion> get questions => CefrDummyData.questions;
  CefrQuestion get currentQuestion => questions[questionIndex.value];
  bool get isLastQuestion => questionIndex.value == questions.length - 1;

  /// Demo helper: tapping the trial card flips between an active trial and a
  /// used-up one so both designs can be reviewed.
  void toggleTrialDemo() {
    if (isPro.value) return;
    trialsUsed.value = limitReached ? CefrDummyData.trialsUsed : trialLimit;
  }

  void openLevelTestIntro() => Get.toNamed<void>(AppRoutes.cefrTestStart);

  void openPackages() => Get.toNamed<void>(AppRoutes.cefrPackages);

  void selectPlan(String id) => selectedPlanId.value = id;

  void setBilling(CefrBilling value) => billing.value = value;

  void openCheckout() => Get.toNamed<void>(AppRoutes.cefrCheckout);

  /// Dummy purchase: unlocks unlimited tests and returns to the home screen.
  void completePurchase() {
    isPro.value = true;
    Get.until((route) => route.settings.name == AppRoutes.cefrTest);
    Get.snackbar(
      'Pro activated',
      '${selectedPlan.name} is active · unlimited CEFR level tests unlocked.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void restorePurchases() {
    Get.snackbar(
      'Restore purchases',
      'No previous purchases found (demo).',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Session flow ------------------------------------------------------------

  void startSpeaking() {
    speakingIndex.value = 0;
    Get.toNamed<void>(AppRoutes.cefrSpeaking);
  }

  void nextSpeaking() {
    if (speakingIndex.value < speakingPrompts.length - 1) {
      speakingIndex.value++;
      return;
    }
    startQuestions();
  }

  void startQuestions() {
    questionIndex.value = 0;
    questionComplete.value = false;
    Get.offNamed<void>(AppRoutes.cefrQuestions);
  }

  void setQuestionComplete(bool value) {
    if (questionComplete.value != value) questionComplete.value = value;
  }

  void nextQuestion() {
    if (!questionComplete.value) return;
    if (isLastQuestion) {
      finishTest();
      return;
    }
    questionComplete.value = false;
    questionIndex.value++;
  }

  void finishTest() {
    if (!isPro.value && trialsUsed.value < trialLimit) trialsUsed.value++;
    Get.offNamed<void>(AppRoutes.cefrResults);
  }

  void exitTest() {
    Get.until((route) => route.settings.name == AppRoutes.cefrTest);
  }

  void openDetailedResults() => Get.toNamed<void>(AppRoutes.cefrResultsDetail);
}
