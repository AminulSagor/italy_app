import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../play_learn_style.dart';

class PlTrailSegment {
  const PlTrailSegment({
    required this.from,
    required this.to,
    required this.color,
    this.dashed = false,
  });

  /// Points in fractional (0..1) coordinates of the painted area.
  final Offset from;
  final Offset to;
  final Color color;
  final bool dashed;
}

/// Paints smooth S-curves between trail nodes.
class PlTrailPainter extends CustomPainter {
  PlTrailPainter(this.segments, {this.width = 5});

  final List<PlTrailSegment> segments;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    for (final PlTrailSegment s in segments) {
      final Offset a = Offset(s.from.dx * size.width, s.from.dy * size.height);
      final Offset b = Offset(s.to.dx * size.width, s.to.dy * size.height);
      final double midY = (a.dy + b.dy) / 2;
      final Path path = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(a.dx, midY, b.dx, midY, b.dx, b.dy);
      final Paint paint = Paint()
        ..color = s.color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width;
      if (!s.dashed) {
        canvas.drawPath(path, paint);
        continue;
      }
      for (final ui.PathMetric m in path.computeMetrics()) {
        double d = 0;
        while (d < m.length) {
          canvas.drawPath(m.extractPath(d, d + 9), paint);
          d += 16;
        }
      }
    }
  }

  @override
  bool shouldRepaint(PlTrailPainter old) => old.segments != segments;
}

enum PlNodeLook { done, current, skipped, locked, finale }

/// Round trail node with icon, small corner badge and caption pill.
class PlTrailNode extends StatelessWidget {
  const PlTrailNode({
    super.key,
    required this.icon,
    required this.label,
    required this.look,
    this.size = 56,
    this.onTap,
    this.caption,
    this.progress,
  });

  final IconData icon;
  final String label;
  final PlNodeLook look;
  final double size;
  final VoidCallback? onTap;

  /// Optional pill shown above the node ("NEXT UP", "2 / 4").
  final String? caption;

  /// When set, renders a progress bar under the label (active milestone).
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final (Color fill, Color border, Color iconColor) = switch (look) {
      PlNodeLook.done => (
        PlColors.lime,
        PlColors.darkGreen,
        PlColors.darkGreen,
      ),
      PlNodeLook.current => (PlColors.darkGreen, PlColors.lime, PlColors.lime),
      PlNodeLook.skipped => (PlColors.peach, PlColors.orange, PlColors.brown),
      PlNodeLook.locked => (PlColors.chip, PlColors.border, PlColors.faintText),
      PlNodeLook.finale => (
        const Color(0xFFFFD9B0),
        PlColors.orange,
        PlColors.brown,
      ),
    };
    final double d = size.w;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (caption != null) ...<Widget>[
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: look == PlNodeLook.current && progress == null
                    ? PlColors.peach
                    : PlColors.lime,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: look == PlNodeLook.current && progress == null
                      ? PlColors.peachBorder
                      : PlColors.darkGreen,
                ),
              ),
              child: Text(
                caption!,
                style: PlText.label(size: 8.5, color: PlColors.deepText),
              ),
            ),
            SizedBox(height: 4.h),
          ],
          SizedBox(
            width: d + 10.w,
            height: d + 10.w,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                if (look == PlNodeLook.current)
                  Container(
                    width: d + 10.w,
                    height: d + 10.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: PlColors.lime, width: 3),
                    ),
                  ),
                Container(
                  width: d,
                  height: d,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: fill,
                    border: Border.all(color: border, width: 2),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: look == PlNodeLook.locked
                            ? PlColors.borderShadow
                            : border,
                        offset: Offset(0, 3.h),
                      ),
                    ],
                  ),
                  child: Icon(icon, size: d * 0.42, color: iconColor),
                ),
                Positioned(right: 2.w, top: 2.w, child: _cornerBadge()),
                if (look == PlNodeLook.current)
                  Positioned(
                    right: 2.w,
                    bottom: 4.w,
                    child: Container(
                      width: 18.w,
                      height: 18.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: PlColors.lime,
                        border: Border.all(
                          color: PlColors.darkGreen,
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        size: 12.sp,
                        color: PlColors.darkGreen,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 4.h),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: 10.w,
              vertical: progress != null ? 6.h : 3.h,
            ),
            decoration: BoxDecoration(
              color: switch (look) {
                PlNodeLook.done => PlColors.paleGreen,
                PlNodeLook.skipped || PlNodeLook.finale => PlColors.peach,
                _ => Colors.white,
              },
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: switch (look) {
                  PlNodeLook.done => PlColors.paleGreenBorder,
                  PlNodeLook.current => PlColors.darkGreen,
                  PlNodeLook.skipped ||
                  PlNodeLook.finale => PlColors.peachBorder,
                  PlNodeLook.locked => PlColors.border,
                },
                width: look == PlNodeLook.current ? 1.6 : 1.2,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  label,
                  style: PlText.label(
                    size: 9,
                    color: look == PlNodeLook.locked
                        ? PlColors.mutedText
                        : PlColors.deepText,
                  ).copyWith(letterSpacing: 0),
                ),
                if (progress != null) ...<Widget>[
                  SizedBox(height: 4.h),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SizedBox(
                        width: 54.w,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6.r),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 4.h,
                            color: PlColors.darkGreen,
                            backgroundColor: PlColors.track,
                          ),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        '${(progress! * 100).round()}%',
                        style: PlText.label(size: 8),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cornerBadge() {
    switch (look) {
      case PlNodeLook.done:
        return _dot(PlColors.darkGreen, Icons.check_rounded, Colors.white);
      case PlNodeLook.skipped:
        return _dot(PlColors.brown, Icons.fast_forward_rounded, Colors.white);
      case PlNodeLook.locked:
      case PlNodeLook.finale:
        return _dot(
          Colors.white,
          Icons.lock_rounded,
          PlColors.mutedText,
          border: PlColors.border,
        );
      case PlNodeLook.current:
        return const SizedBox.shrink();
    }
  }

  Widget _dot(Color fill, IconData icon, Color fg, {Color? border}) {
    return Container(
      width: 17.w,
      height: 17.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: Border.all(color: border ?? Colors.white, width: 1.5),
      ),
      child: Icon(icon, size: 10.sp, color: fg),
    );
  }
}

/// Grey (or lime) connector pill between regions, e.g. "AHEAD · LOCAL CULTURE".
class PlConnectorPill extends StatelessWidget {
  const PlConnectorPill(
    this.text, {
    super.key,
    this.icon = Icons.signpost_rounded,
    this.highlight = false,
  });

  final String text;
  final IconData icon;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: highlight ? PlColors.lime : Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: highlight ? PlColors.darkGreen : PlColors.border,
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 11.sp, color: PlColors.deepText),
          SizedBox(width: 4.w),
          Text(text, style: PlText.label(size: 8.5, color: PlColors.deepText)),
        ],
      ),
    );
  }
}

/// Subtle grid background used behind the map and skill trail.
class PlGridBackground extends StatelessWidget {
  const PlGridBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _GridPainter(), child: child);
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()
      ..color = const Color(0x0F2F6A0E)
      ..strokeWidth = 1;
    const double step = 22;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => false;
}

/// Bottom tab bar used on the map / milestone screens.
class PlBottomTabs extends StatelessWidget {
  const PlBottomTabs({
    super.key,
    required this.items,
    required this.selected,
    required this.onTap,
  });

  final List<(IconData, String)> items;
  final int selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16.w,
        8.h,
        16.w,
        8.h + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: PlColors.border)),
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < items.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  margin: EdgeInsets.symmetric(horizontal: 10.w),
                  padding: EdgeInsets.symmetric(vertical: 6.h),
                  decoration: BoxDecoration(
                    color: i == selected
                        ? PlColors.limeSoft
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: i == selected
                          ? PlColors.paleGreenBorder
                          : Colors.transparent,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        items[i].$1,
                        size: 18.sp,
                        color: i == selected
                            ? PlColors.darkGreen
                            : PlColors.mutedText,
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        items[i].$2,
                        style: PlText.label(
                          size: 9,
                          color: i == selected
                              ? PlColors.darkGreen
                              : PlColors.mutedText,
                        ).copyWith(letterSpacing: 0),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Small white toast card (milestone locked / trail result).
class PlToastCard extends StatelessWidget {
  const PlToastCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconFill,
    required this.title,
    required this.subtitle,
    required this.onClose,
    this.action,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconFill;
  final String title;
  final String subtitle;
  final VoidCallback onClose;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: plChunky(radius: 20, depth: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 34.w,
                  height: 34.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: iconFill,
                  ),
                  child: Icon(icon, size: 18.sp, color: iconColor),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: PlText.body(size: 13, weight: FontWeight.w800),
                      ),
                      Text(subtitle, style: PlText.caption(size: 10)),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: onClose,
                  child: Icon(
                    Icons.close_rounded,
                    size: 18.sp,
                    color: PlColors.text,
                  ),
                ),
              ],
            ),
            if (action != null) ...<Widget>[SizedBox(height: 12.h), action!],
          ],
        ),
      ),
    );
  }
}
