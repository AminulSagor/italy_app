import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/api_error_handler.dart';
import '../../courses/sub_features/chapter_detail/models/chapter_detail_models.dart'
    show ChapterVideoAccessModel;
import '../models/survival_italian_models.dart';
import '../services/italian_tts_service.dart';
import '../services/practice_hub_api_service.dart';
import '../views/survival_italian/survival_sentences_view.dart';
import 'practice_hub_controller.dart';

/// One situation's page, or the main introduction's, and its sentence list.
class SurvivalGuideController extends GetxController {
  SurvivalGuideController({
    required this.guideId,
    required this.title,
    required this.isMainGuide,
    required PracticeHubApiService apiService,
    required ItalianTtsService ttsService,
    required PracticeHubController practiceHubController,
  }) : _apiService = apiService,
       _ttsService = ttsService,
       _practiceHubController = practiceHubController;

  static const int _videoCompletionPercent = 80;

  final String guideId;
  final String title;
  final bool isMainGuide;
  final PracticeHubApiService _apiService;
  final ItalianTtsService _ttsService;
  final PracticeHubController _practiceHubController;

  final Rxn<SurvivalSituationDetailModel> details =
      Rxn<SurvivalSituationDetailModel>();
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  final RxList<SurvivalSentenceModel> sentences = <SurvivalSentenceModel>[].obs;
  final RxBool isSentencesLoading = false.obs;
  final RxString sentencesError = ''.obs;
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;

  final RxString speakingSentenceId = ''.obs;
  int _ttsRequestId = 0;
  bool _isCompleted = false;

  RxBool get isOpeningPdf => _practiceHubController.isOpeningSurvivalPdf;

  List<SurvivalSentenceModel> get visibleSentences {
    final String query = searchQuery.value.toLowerCase();
    if (query.isEmpty) return sentences.toList(growable: false);

    return sentences
        .where(
          (SurvivalSentenceModel sentence) =>
              sentence.italianSentence.toLowerCase().contains(query) ||
              sentence.bengaliTranslation.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  @override
  void onInit() {
    super.onInit();
    unawaited(loadDetails());
  }

  Future<void> loadDetails() async {
    if (isLoading.value) return;

    isLoading.value = true;
    error.value = '';
    try {
      final ApiResult<SurvivalSituationDetailModel> result =
          await ApiErrorHandler.call<SurvivalSituationDetailModel>(
            () =>
                _apiService.fetchSurvivalSituationDetails(situationId: guideId),
            showError: false,
          );
      if (!result.isSuccess || result.data == null) {
        error.value =
            result.error ?? 'unable_to_load_survival_italian_situations'.tr;
        return;
      }

      details.value = result.data;
      _isCompleted = _isCompleted || result.data!.situation.isCompleted;
    } finally {
      isLoading.value = false;
    }
  }

  Future<ChapterVideoAccessModel?> loadVideoAccess({
    bool forceRefresh = false,
  }) async {
    final ApiResult<ChapterVideoAccessModel> result =
        await ApiErrorHandler.call<ChapterVideoAccessModel>(
          () => _apiService.fetchSurvivalVideoAccess(situationId: guideId),
          showError: false,
        );
    return result.data;
  }

  void onVideoProgress(int watchedPercent, int timeSpentSeconds) {
    if (watchedPercent >= _videoCompletionPercent) unawaited(_complete());
  }

  void openPdf() {
    unawaited(
      _practiceHubController.showSurvivalPdf(
        guideId,
        tracksCompletion: !isMainGuide,
      ),
    );
  }

  void openSentences() {
    final SurvivalSituationDetailModel? current = details.value;
    if (current == null) return;

    unawaited(loadSentences());
    // With no video or PDF to finish, opening the list is what counts.
    if (current.videoFileId == null && current.resource == null) {
      unawaited(_complete());
    }
    Get.to<void>(() => SurvivalSentencesView(guideId: guideId))?.whenComplete(
      () {
        stopSpeaking();
        clearSearch();
      },
    );
  }

  Future<void> loadSentences() async {
    if (isSentencesLoading.value) return;

    isSentencesLoading.value = true;
    sentencesError.value = '';
    try {
      final ApiResult<List<SurvivalSentenceModel>> result =
          await ApiErrorHandler.call<List<SurvivalSentenceModel>>(
            () => _apiService.fetchSurvivalSentences(situationId: guideId),
            showError: false,
          );
      if (!result.isSuccess || result.data == null) {
        sentencesError.value =
            result.error ?? 'unable_to_load_survival_italian_situations'.tr;
        return;
      }

      sentences.assignAll(result.data!);
    } finally {
      isSentencesLoading.value = false;
    }
  }

  void onSearchChanged(String value) => searchQuery.value = value.trim();

  void clearSearch() {
    if (isClosed) return;
    searchController.clear();
    searchQuery.value = '';
  }

  Future<void> toggleSpeaking(SurvivalSentenceModel sentence) async {
    final bool wasSpeaking = speakingSentenceId.value == sentence.id;
    await stopSpeaking();
    if (wasSpeaking || isClosed) return;

    final int requestId = ++_ttsRequestId;
    speakingSentenceId.value = sentence.id;
    try {
      final bool started = await _ttsService.speakText(
        sentence.italianSentence,
        locale: 'it-IT',
      );
      if (!started && requestId == _ttsRequestId) {
        Get.snackbar(
          'pronunciation_unavailable'.tr,
          'Install or enable an Italian voice on this device and try again.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      if (requestId == _ttsRequestId) speakingSentenceId.value = '';
    }
  }

  Future<void> stopSpeaking() async {
    _ttsRequestId++;
    speakingSentenceId.value = '';
    await _ttsService.stop();
  }

  Future<void> _complete() async {
    if (isMainGuide || _isCompleted) return;

    _isCompleted = true;
    // A failed request may be tried again by the next progress report.
    _isCompleted = await _practiceHubController.completeSurvivalSituation(
      guideId,
    );
  }

  @override
  void onClose() {
    unawaited(stopSpeaking());
    searchController.dispose();
    super.onClose();
  }
}
