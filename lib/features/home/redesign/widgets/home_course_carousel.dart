import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/course_card_thumbnail.dart';
import '../../../../core/widgets/redesign_surface.dart';
import '../../../courses/models/course_models.dart';

/// Dark backgrounds for courses without a thumbnail.
const List<List<Color>> kCourseCardGradients = <List<Color>>[
  <Color>[Color(0xFF141414), Color(0xFF2B2119), Color(0xFF6B4A24)],
  <Color>[Color(0xFF141414), Color(0xFF2E2E2E), Color(0xFF707070)],
  <Color>[Color(0xFF10160D), Color(0xFF1C2B14), Color(0xFF3F6A22)],
  <Color>[Color(0xFF11151B), Color(0xFF1B2735), Color(0xFF3B5B7C)],
];

LinearGradient courseCardGradient(String courseId) {
  final int seed = courseId.codeUnits.fold<int>(0, (int a, int b) => a + b);
  return LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: kCourseCardGradients[seed % kCourseCardGradients.length],
  );
}

Widget? courseCardBackground(CourseCardModel course) {
  final String? url = course.thumbnailUrl;
  return url == null ? null : CourseCardThumbnail(url: url);
}

String courseActionLabel(CourseCardModel course) {
  if (course.progress > 0) return 'hr_resume'.tr;
  return course.isEnrolled == false ? 'hr_enroll_now'.tr : 'hr_start'.tr;
}

class HomeCourseCarousel extends StatelessWidget {
  const HomeCourseCarousel({
    required this.courses,
    required this.onCourseTap,
    super.key,
  });

  final List<CourseCardModel> courses;
  final ValueChanged<CourseCardModel> onCourseTap;

  @override
  Widget build(BuildContext context) {
    // Grows with the reader's text size so the title never overlaps.
    final double textScale =
        MediaQuery.textScalerOf(context).scale(20).clamp(20, 32) / 20;

    return SizedBox(
      height: 187.w + 110.w * (textScale - 1),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        itemCount: courses.length,
        separatorBuilder: (_, _) => SizedBox(width: 12.w),
        itemBuilder: (BuildContext context, int index) => SizedBox(
          width: 326.w,
          child: _HomeCourseCard(
            course: courses[index],
            onTap: () => onCourseTap(courses[index]),
          ),
        ),
      ),
    );
  }
}

class _HomeCourseCard extends StatelessWidget {
  const _HomeCourseCard({required this.course, required this.onTap});

  final CourseCardModel course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RedesignSurface(
      radius: 32,
      borderWidth: 2,
      borderColor: RedesignColors.edge,
      edgeColor: RedesignColors.edge,
      gradient: courseCardGradient(course.id),
      background: courseCardBackground(course),
      onTap: onTap,
      semanticLabel: '${course.title}, ${courseActionLabel(course)}',
      padding: EdgeInsets.fromLTRB(20.w, 20.w, 20.w, 19.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: 80.w),
              child: Text(
                course.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 20.sp,
                  height: 1.24,
                  letterSpacing: -0.3,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          Row(
            children: <Widget>[
              Expanded(child: _CourseProgressBar(progress: course.progress)),
              SizedBox(width: 32.w),
              Container(
                constraints: BoxConstraints(minHeight: 35.w),
                padding: EdgeInsets.symmetric(horizontal: 17.w),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.24),
                  borderRadius: BorderRadius.circular(100.w),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.play_circle_rounded,
                      size: 18.w,
                      color: Colors.white,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      courseActionLabel(course),
                      style: TextStyle(
                        fontSize: 13.sp,
                        letterSpacing: 0.3,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CourseProgressBar extends StatelessWidget {
  const _CourseProgressBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10.w),
      child: LinearProgressIndicator(
        value: progress.clamp(0.0, 1.0),
        minHeight: 6.w,
        color: const Color(0xFFE3E3E2),
        backgroundColor: Colors.white.withValues(alpha: 0.22),
      ),
    );
  }
}
