import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/widgets/redesign_surface.dart';
import '../../../../courses/models/course_models.dart';
import '../../../../home/redesign/widgets/home_course_carousel.dart';
import '../controllers/course_catalog_controller.dart';

class CourseCatalogRedesignView extends GetView<CourseCatalogController> {
  const CourseCatalogRedesignView({super.key});

  static const List<String> _levels = <String>['A1', 'A2', 'B1', 'CILS'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RedesignColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Obx(() => _Header(total: controller.totalCourses.value)),
            Expanded(
              child: RefreshIndicator(
                color: RedesignColors.green,
                onRefresh: controller.refreshCourses,
                child: CustomScrollView(
                  controller: controller.scrollController,
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: <Widget>[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 8.w),
                        child: _SearchField(controller: controller),
                      ),
                    ),
                    SliverToBoxAdapter(child: _filters()),
                    Obx(_results),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filters() {
    return Obx(() {
      final Map<String, String> filters = <String, String>{
        CourseCatalogController.allFilter: 'hr_filter_all'.tr,
        CourseCatalogController.inProgressFilter: 'hr_filter_in_progress'.tr,
        for (final String level in _levels) level: level,
      };
      final String selected = controller.selectedFilter.value;

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: <Widget>[
            for (final MapEntry<String, String> filter in filters.entries)
              Padding(
                padding: EdgeInsets.only(right: 4.w),
                child: _FilterChip(
                  label: filter.value,
                  isSelected: filter.key == selected,
                  onTap: () => controller.selectFilter(filter.key),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _results() {
    final List<CourseCardModel> courses = controller.filteredCourses;
    final bool isLoading =
        controller.isLoading.value || controller.isLoadingMore.value;

    if (courses.isEmpty) {
      final String error = controller.errorMessage.value;
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: isLoading
              ? const CircularProgressIndicator(color: RedesignColors.green)
              : Padding(
                  padding: EdgeInsets.all(32.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        error.isNotEmpty
                            ? error
                            : controller.courses.isEmpty &&
                                  controller.searchQuery.value.isEmpty
                            ? 'hr_no_courses'.tr
                            : 'hr_no_match'.tr,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                          color: RedesignColors.mutedText,
                        ),
                      ),
                      if (error.isNotEmpty)
                        TextButton(
                          onPressed: () =>
                              unawaited(controller.refreshCourses()),
                          child: Text('retry'.tr),
                        ),
                    ],
                  ),
                ),
        ),
      );
    }

    final bool isDefaultList =
        controller.selectedFilter.value == CourseCatalogController.allFilter &&
        controller.searchQuery.value.isEmpty;
    final CourseCardModel? current = isDefaultList
        ? courses.firstWhereOrNull(CourseCatalogController.isInProgress)
        : null;
    final int total = controller.totalCourses.value;

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16.w, 23.w, 16.w, 36.h),
      sliver: SliverMainAxisGroup(
        slivers: <Widget>[
          if (current != null)
            SliverToBoxAdapter(
              child: Column(
                children: <Widget>[
                  _SectionHeader(
                    title: 'continue_learning'.tr,
                    trailing: 'hr_percent_complete'.trParams(<String, String>{
                      'percent': '${(current.progress * 100).round()}',
                    }),
                    isStrong: true,
                  ),
                  SizedBox(height: 7.w),
                  AllCoursesCard(
                    course: current,
                    onTap: () => controller.onCourseTap(current),
                  ),
                  SizedBox(height: 23.w),
                ],
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: 7.w),
              child: _SectionHeader(
                title: 'hr_course_catalog'.tr,
                trailing: 'hr_showing'.trParams(<String, String>{
                  'shown': '${courses.length}',
                  'total': '$total',
                }),
              ),
            ),
          ),
          SliverList.separated(
            itemCount: courses.length + (isLoading ? 1 : 0),
            separatorBuilder: (_, _) => SizedBox(height: 14.w),
            itemBuilder: (BuildContext context, int index) {
              if (index >= courses.length) {
                return const Center(
                  child: CircularProgressIndicator(color: RedesignColors.green),
                );
              }
              final CourseCardModel course = courses[index];
              return AllCoursesCard(
                course: course,
                onTap: () => controller.onCourseTap(course),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 14.w, 16.w, 5.w),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE9EBE6))),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 44.w,
            child: RedesignSurface(
              radius: 22,
              borderWidth: 2,
              borderColor: RedesignColors.edge,
              edgeColor: RedesignColors.edge,
              edgeHeight: 3,
              color: Colors.white,
              onTap: () => Get.back<void>(),
              semanticLabel: MaterialLocalizations.of(
                context,
              ).backButtonTooltip,
              child: SizedBox(
                height: 40.w,
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 20.w,
                  color: RedesignColors.text,
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'hr_all_courses'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 22.sp,
                letterSpacing: -0.6,
                fontWeight: FontWeight.w800,
                color: RedesignColors.text,
              ),
            ),
          ),
          if (total > 0)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.w),
              decoration: BoxDecoration(
                color: RedesignColors.softLime,
                borderRadius: BorderRadius.circular(100.w),
                border: Border.all(color: const Color(0xFF92D96A)),
              ),
              child: Text(
                total == 1
                    ? 'hr_course_count_one'.tr
                    : 'hr_course_count'.trParams(<String, String>{
                        'count': '$total',
                      }),
                style: TextStyle(
                  fontSize: 12.sp,
                  height: 1.35,
                  letterSpacing: 0.3,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0E2600),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final CourseCatalogController controller;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(24.w),
      borderSide: BorderSide(color: color),
    );

    return TextField(
      controller: controller.searchController,
      onChanged: controller.onSearchChanged,
      textInputAction: TextInputAction.search,
      cursorColor: RedesignColors.green,
      style: TextStyle(fontSize: 14.sp, color: RedesignColors.text),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        hintText: 'hr_search_hint'.tr,
        hintStyle: TextStyle(fontSize: 14.sp, color: RedesignColors.mutedText),
        prefixIcon: Icon(
          Icons.search_rounded,
          size: 21.w,
          color: RedesignColors.mutedText,
        ),
        prefixIconConstraints: BoxConstraints(minWidth: 45.w),
        contentPadding: EdgeInsets.symmetric(vertical: 14.w),
        constraints: BoxConstraints(minHeight: 48.w),
        enabledBorder: border(RedesignColors.edge),
        focusedBorder: border(RedesignColors.green),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: isSelected,
      child: RedesignSurface(
        radius: 18,
        borderWidth: 1,
        borderColor: isSelected ? RedesignColors.green : RedesignColors.edge,
        edgeColor: isSelected ? RedesignColors.darkGreen : RedesignColors.edge,
        edgeHeight: 3,
        color: isSelected ? RedesignColors.green : Colors.white,
        onTap: onTap,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.w),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            height: 1.4,
            letterSpacing: 0.3,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : RedesignColors.text,
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.trailing,
    this.isStrong = false,
  });

  final String title;
  final String trailing;
  final bool isStrong;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 17.sp,
              height: 1.4,
              letterSpacing: -0.3,
              fontWeight: FontWeight.w700,
              color: RedesignColors.text,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          trailing,
          style: TextStyle(
            fontSize: (isStrong ? 11 : 12).sp,
            letterSpacing: isStrong ? 0.4 : 0,
            fontWeight: isStrong ? FontWeight.w700 : FontWeight.w400,
            color: isStrong
                ? RedesignColors.darkGreen
                : RedesignColors.mutedText,
          ),
        ),
      ],
    );
  }
}

class AllCoursesCard extends StatelessWidget {
  const AllCoursesCard({required this.course, required this.onTap, super.key});

  final CourseCardModel course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isStarted = course.progress > 0;

    return RedesignSurface(
      radius: 32,
      borderWidth: 2,
      borderColor: const Color(0xFFD1D5DB),
      edgeColor: const Color(0xFFD1D5DB),
      glow: Colors.black.withValues(alpha: 0.08),
      gradient: courseCardGradient(course.id),
      background: courseCardBackground(course),
      onTap: onTap,
      semanticLabel: '${course.title}, ${courseActionLabel(course)}',
      padding: EdgeInsets.fromLTRB(16.w, 15.w, 16.w, 14.w),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: 154.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              course.totalLessons == null
                  ? ''
                  : 'hr_lessons'.trParams(<String, String>{
                      'done': '${course.completedLessons ?? 0}',
                      'total': '${course.totalLessons}',
                    }),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 10.5.sp,
                height: 1.4,
                letterSpacing: 0.4,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 8.w, bottom: 14.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 20.sp,
                      height: 1.3,
                      letterSpacing: -0.4,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  if (course.subtitle.isNotEmpty) ...<Widget>[
                    SizedBox(height: 4.w),
                    Text(
                      course.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        height: 1.4,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Row(
              children: <Widget>[
                Expanded(
                  child: Container(
                    height: 8.w,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8.w),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: course.progress.clamp(0.0, 1.0),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3E3E2),
                          borderRadius: BorderRadius.circular(8.w),
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16.w),
                Container(
                  constraints: BoxConstraints(minHeight: 35.w),
                  padding: EdgeInsets.symmetric(horizontal: 17.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD8D6D4),
                    borderRadius: BorderRadius.circular(100.w),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (isStarted) ...<Widget>[
                        Icon(
                          Icons.play_arrow_rounded,
                          size: 18.w,
                          color: RedesignColors.text,
                        ),
                        SizedBox(width: 5.w),
                      ],
                      Text(
                        courseActionLabel(course),
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          letterSpacing: 0.2,
                          fontWeight: FontWeight.w700,
                          color: RedesignColors.text,
                        ),
                      ),
                      if (!isStarted) ...<Widget>[
                        SizedBox(width: 6.w),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 17.w,
                          color: RedesignColors.text,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
