import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/models/learning_activity_models.dart';
import '../../../../core/models/rewarded_ads_models.dart';
import '../../../../core/services/native_ads/native_ads_service.dart';
import '../../../../core/widgets/ads/native_ad_slot.dart';
import '../../../../core/widgets/learning_activity_page_scope.dart';
import '../../controllers/practice_hub_controller.dart';
import '../../models/survival_italian_models.dart';
import '../job_sentences/_widgets/job_redesign_widgets.dart';
import '../job_sentences/_widgets/job_track_card_palette.dart';
import '_widgets/survival_page_message.dart';
import '_widgets/survival_situation_cards.dart' show survivalIconFor;

/// Redesigned Survival Italian page. [SurvivalItalianView] is the previous
/// version.
class SurvivalItalianRedesignView extends GetView<PracticeHubController> {
  const SurvivalItalianRedesignView({super.key});

  @override
  Widget build(BuildContext context) {
    return LearningActivityPageScope(
      activityKind: LearningActivityKind.survivalItalian,
      sourceId: 'survival_italian_view',
      child: Scaffold(
        backgroundColor: JobRedesignColors.background,
        bottomNavigationBar: const _ProgressBar(),
        body: Obx(() {
          final SurvivalMainGuideModel? guide =
              controller.survivalMainGuide.value;
          final List<SurvivalSituationModel> items = controller
              .survivalItalianItems
              .toList(growable: false);
          final String error = controller.survivalError.value;

          return JobRedesignPage(
            title: 'gen_survival_italian'.tr,
            onRefresh: () => controller.loadSurvivalItalian(showError: true),
            children: <Widget>[
              if (guide != null) ...<Widget>[
                _MainGuideCard(
                  guide: guide,
                  onTap: controller.openSurvivalMainGuide,
                ),
                SizedBox(height: 12.w),
              ],
              _EmergencyCard(onTap: controller.callSurvivalEmergencyNumber),
              SizedBox(height: 16.w),
              if (items.isNotEmpty)
                _Situations(
                  items: items,
                  onTap: controller.openSurvivalSituation,
                )
              else if (controller.isSurvivalLoading.value)
                const SurvivalPageLoading()
              else
                SurvivalPageMessage(
                  message: error.isEmpty
                      ? 'no_survival_italian_situations_are_available'.tr
                      : error,
                  onRetry: () =>
                      controller.loadSurvivalItalian(showError: true),
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _MainGuideCard extends StatelessWidget {
  const _MainGuideCard({required this.guide, required this.onTap});

  final SurvivalMainGuideModel guide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return JobRedesignCard(
      color: JobRedesignColors.darkGreen,
      borderColor: JobRedesignColors.darkGreen,
      padding: EdgeInsets.all(14.w),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: JobRedesignColors.lime,
              borderRadius: BorderRadius.circular(12.w),
            ),
            child: Icon(
              Icons.play_arrow_rounded,
              size: 26.w,
              color: JobRedesignColors.darkGreen,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'GUIDE PRATICHE',
                  style: jobRedesignText(
                    10,
                    weight: FontWeight.w700,
                    color: JobRedesignColors.lime,
                  ),
                ),
                SizedBox(height: 3.w),
                Text(
                  guide.title,
                  style: jobRedesignText(
                    19,
                    weight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                if (guide.subtitleBn != null) ...<Widget>[
                  SizedBox(height: 4.w),
                  Text(
                    guide.subtitleBn!,
                    style: jobRedesignText(
                      13,
                      color: Colors.white.withValues(alpha: 0.88),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 6.w),
          Icon(
            Icons.chevron_right_rounded,
            size: 26.w,
            color: const Color(0xFFD6F5C2),
          ),
        ],
      ),
    );
  }
}

class _EmergencyCard extends StatelessWidget {
  const _EmergencyCard({required this.onTap});

  static const Color _red = Color(0xFFC62828);

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return JobRedesignCard(
      color: const Color(0xFFFFF1F0),
      borderColor: const Color(0xFFF5C9C6),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: const Color(0xFFFFDEDB),
              borderRadius: BorderRadius.circular(10.w),
            ),
            child: Icon(Icons.emergency_rounded, size: 21.w, color: _red),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              '112 জরুরি সহায়তা',
              style: jobRedesignText(16, weight: FontWeight.w800),
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 8.w),
            decoration: BoxDecoration(
              color: _red,
              borderRadius: BorderRadius.circular(9.w),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.call_rounded, size: 15.w, color: Colors.white),
                SizedBox(width: 5.w),
                Text(
                  'Chiama 112',
                  style: jobRedesignText(
                    12,
                    weight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The situation grid, split by the native ad where the ad settings place it.
class _Situations extends StatelessWidget {
  const _Situations({required this.items, required this.onTap});

  static const int _columnCount = 2;

  final List<SurvivalSituationModel> items;
  final void Function(SurvivalSituationModel item) onTap;

  @override
  Widget build(BuildContext context) {
    final NativeAdsService ads = Get.find<NativeAdsService>();
    final int? firstAfter = ads
        .placementConfiguration(NativeAdPlacement.survivalItalian)
        ?.firstAfter;
    final int? boundary =
        firstAfter != null &&
            ads.canRequestPlacement(NativeAdPlacement.survivalItalian)
        ? completeGridRowBoundary(
            firstAfter: firstAfter,
            leadingItemCount: 0,
            gridItemCount: items.length,
            columnCount: _columnCount,
          )
        : null;

    if (boundary == null) return _grid(context, items);

    return Column(
      children: <Widget>[
        _grid(context, items.take(boundary).toList(growable: false)),
        SizedBox(height: 14.w),
        NativeAdSlot(
          placement: NativeAdPlacement.survivalItalian,
          slotId: 'survival-italian:$boundary',
        ),
        if (boundary < items.length) ...<Widget>[
          SizedBox(height: 14.w),
          _grid(context, items.skip(boundary).toList(growable: false)),
        ],
      ],
    );
  }

  Widget _grid(BuildContext context, List<SurvivalSituationModel> gridItems) {
    // Grows the fixed row height with the reader's text size.
    final double textFactor = MediaQuery.textScalerOf(context).scale(14) / 14;

    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: gridItems.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _columnCount,
        mainAxisSpacing: 10.w,
        crossAxisSpacing: 10.w,
        mainAxisExtent: 128.w * (textFactor < 1 ? 1 : textFactor),
      ),
      itemBuilder: (BuildContext context, int index) {
        final SurvivalSituationModel item = gridItems[index];
        return _SituationCard(item: item, onTap: () => onTap(item));
      },
    );
  }
}

class _SituationCard extends StatelessWidget {
  const _SituationCard({required this.item, required this.onTap});

  final SurvivalSituationModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final JobTrackCardPalette palette = jobTrackCardPalette(
      item.cardColor,
      fallback: const Color(0xFFE8F7EA),
    );
    final String? subtitleBn = item.subtitleBn;

    return JobRedesignCard(
      color: palette.background,
      borderColor: palette.border,
      padding: EdgeInsets.all(10.w),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 32.w,
                height: 32.w,
                decoration: BoxDecoration(
                  color: palette.iconSurface,
                  borderRadius: BorderRadius.circular(9.w),
                ),
                child: Icon(
                  survivalIconFor(item.iconKey),
                  size: 19.w,
                  color: palette.accent,
                ),
              ),
              const Spacer(),
              if (item.isCompleted)
                Icon(
                  Icons.check_circle_rounded,
                  size: 20.w,
                  color: JobRedesignColors.green,
                  semanticLabel: 'completed'.tr,
                ),
              Icon(
                Icons.chevron_right_rounded,
                size: 22.w,
                color: palette.accent,
              ),
            ],
          ),
          SizedBox(height: 8.w),
          Flexible(
            child: Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: jobRedesignText(14, weight: FontWeight.w800, height: 1.2),
            ),
          ),
          if (subtitleBn != null) ...<Widget>[
            SizedBox(height: 2.w),
            Text(
              subtitleBn,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: jobRedesignText(12, color: JobRedesignColors.mutedText),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProgressBar extends GetView<PracticeHubController> {
  const _ProgressBar();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.survivalItalianItems.isEmpty) {
        return const SizedBox.shrink();
      }

      return DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: JobRedesignColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(18.w, 12.w, 18.w, 12.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Situazioni apprese',
                        style: jobRedesignText(14, weight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      '${controller.survivalSituationsLearned}/'
                      '${controller.survivalTotalSituations}',
                      style: jobRedesignText(
                        14,
                        weight: FontWeight.w800,
                        color: JobRedesignColors.green,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.w),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99.w),
                  child: LinearProgressIndicator(
                    value: controller.survivalLearningProgress,
                    minHeight: 6.w,
                    backgroundColor: JobRedesignColors.softGreen,
                    color: JobRedesignColors.green,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
