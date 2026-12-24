import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/widgets/redesign_surface.dart';
import '../streak_models.dart';
import 'streak_style.dart';

class StreakCalendarCard extends StatelessWidget {
  const StreakCalendarCard({
    required this.calendar,
    required this.month,
    required this.selectedDay,
    required this.isPickingMonth,
    required this.onMoveMonth,
    required this.onTogglePicker,
    required this.onPickYear,
    required this.onPickMonth,
    required this.onSelectDay,
    super.key,
  });

  final StreakCalendar calendar;
  final DateTime month;
  final DateTime selectedDay;
  final bool isPickingMonth;
  final ValueChanged<int> onMoveMonth;
  final VoidCallback onTogglePicker;
  final ValueChanged<int> onPickYear;
  final ValueChanged<int> onPickMonth;
  final ValueChanged<DateTime> onSelectDay;

  @override
  Widget build(BuildContext context) {
    final DateTime? missed = calendar.missedDay;
    final bool hasMissedDay =
        missed != null &&
        missed.year == month.year &&
        missed.month == month.month;

    return GestureDetector(
      onHorizontalDragEnd: (DragEndDetails details) {
        final double velocity = details.primaryVelocity ?? 0;
        if (velocity != 0) onMoveMonth(velocity < 0 ? 1 : -1);
      },
      child: RedesignSurface(
        radius: 32,
        borderWidth: 2,
        borderColor: StreakColors.greyEdge,
        edgeColor: StreakColors.greyEdge,
        color: Colors.white,
        padding: EdgeInsets.fromLTRB(16.w, 18.w, 16.w, 16.w),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                StreakRoundButton(
                  icon: Icons.chevron_left_rounded,
                  color: StreakColors.grey,
                  onTap: () => onMoveMonth(-1),
                ),
                Expanded(
                  child: InkWell(
                    onTap: onTogglePicker,
                    borderRadius: BorderRadius.circular(12.w),
                    child: Column(
                      children: <Widget>[
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            children: <Widget>[
                              Text(
                                streakDate('MMMM y', month),
                                style: TextStyle(
                                  fontSize: 19.sp,
                                  height: 1.3,
                                  letterSpacing: -0.4,
                                  fontWeight: FontWeight.w700,
                                  color: RedesignColors.text,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Icon(
                                isPickingMonth
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                size: 20.w,
                                color: StreakColors.main,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          <String>[
                            streakDays(
                              'ds_active_days',
                              calendar.activeDaysIn(month),
                            ),
                            if (hasMissedDay) 'ds_one_missed'.tr,
                          ].join(' · '),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.sp,
                            height: 1.4,
                            letterSpacing: 0.2,
                            fontWeight: FontWeight.w700,
                            color: StreakColors.main,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                StreakRoundButton(
                  icon: Icons.chevron_right_rounded,
                  color: StreakColors.grey,
                  onTap: () => onMoveMonth(1),
                ),
              ],
            ),
            SizedBox(height: 16.w),
            if (isPickingMonth) _picker() else ..._days(),
          ],
        ),
      ),
    );
  }

  List<Widget> _days() {
    final int leading = DateTime(month.year, month.month).weekday - 1;
    final int length = StreakCalendar.daysInMonth(month);
    final int rows = ((leading + length) / 7).ceil();
    // Monday 5 January 2026 starts the row of weekday letters.
    final DateTime monday = DateTime(2026, 1, 5);

    return <Widget>[
      Row(
        children: <Widget>[
          for (int day = 0; day < 7; day++)
            Expanded(
              child: Text(
                streakDate('ccccc', StreakCalendar.addDays(monday, day)),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  color: RedesignColors.mutedText,
                ),
              ),
            ),
        ],
      ),
      SizedBox(height: 6.w),
      for (int row = 0; row < rows; row++)
        Row(
          children: <Widget>[
            for (int column = 0; column < 7; column++)
              Expanded(child: _cell(row * 7 + column - leading + 1, length)),
          ],
        ),
      SizedBox(height: 12.w),
      const Divider(height: 1, color: Color(0xFFE9EBE6)),
      SizedBox(height: 11.w),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          _legend('ds_legend_streak'.tr, _dot(StreakColors.main)),
          if (calendar.isLost)
            _legend('ds_legend_missed'.tr, const _MissedBadge())
          else
            _legend(
              'ds_legend_today'.tr,
              _dot(StreakColors.main, border: const Color(0xFFFDBA74)),
            ),
          _legend(
            'ds_legend_freeze'.tr,
            _dot(const Color(0xFFFEF3C7), border: const Color(0xFFF59E0B)),
          ),
        ],
      ),
    ];
  }

  Widget _cell(int day, int length) {
    if (day < 1 || day > length) return const SizedBox.shrink();
    final DateTime date = DateTime(month.year, month.month, day);
    final StreakDayState state = calendar.stateOf(date);
    return _DayCell(
      day: day,
      state: state,
      isSelected: date == selectedDay,
      semanticLabel: streakDate('EEEE, MMM d', date),
      onTap: state == StreakDayState.upcoming ? null : () => onSelectDay(date),
    );
  }

  Widget _legend(String label, Widget marker) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      marker,
      SizedBox(width: 6.w),
      Text(
        label,
        style: TextStyle(fontSize: 12.sp, color: RedesignColors.mutedText),
      ),
    ],
  );

  Widget _dot(Color color, {Color? border}) => Container(
    width: 13.w,
    height: 13.w,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: border == null ? null : Border.all(color: border, width: 1.5.w),
    ),
  );

  Widget _picker() {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            for (int offset = -1; offset <= 1; offset++) ...<Widget>[
              if (offset > -1) SizedBox(width: 8.w),
              Expanded(
                child: _PickerChip(
                  label: '${calendar.today.year + offset}',
                  isSelected: calendar.today.year + offset == month.year,
                  onTap: () => onPickYear(calendar.today.year + offset),
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: 8.w),
        for (int row = 0; row < 4; row++)
          Padding(
            padding: EdgeInsets.only(top: 8.w),
            child: Row(
              children: <Widget>[
                for (int column = 0; column < 3; column++) ...<Widget>[
                  if (column > 0) SizedBox(width: 8.w),
                  Expanded(child: _monthChip(row * 3 + column + 1)),
                ],
              ],
            ),
          ),
        SizedBox(height: 18.w),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'ds_tap_month'.tr,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: RedesignColors.mutedText,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            _PickerChip(
              label: 'ds_cancel'.tr,
              isSelected: false,
              color: Colors.white,
              verticalPadding: 5,
              onTap: onTogglePicker,
            ),
          ],
        ),
      ],
    );
  }

  Widget _monthChip(int value) {
    final DateTime date = DateTime(month.year, value);
    return _PickerChip(
      label: streakDate('LLL', date),
      isSelected: value == month.month,
      hasActivity: calendar.activeDaysIn(date) > 0,
      onTap: () => onPickMonth(value),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.state,
    required this.isSelected,
    required this.semanticLabel,
    required this.onTap,
  });

  final int day;
  final StreakDayState state;
  final bool isSelected;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool isStreak =
        state == StreakDayState.active || state == StreakDayState.today;
    final bool isMissed = state == StreakDayState.missed;
    final bool isFrozen = state == StreakDayState.frozen;
    final BorderRadius radius = BorderRadius.circular(10.w);

    return Semantics(
      button: onTap != null,
      selected: isSelected,
      label: semanticLabel,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AspectRatio(
          aspectRatio: 1,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              // The dark ring sits outside the cell, as in the design.
              if (isSelected)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(13.w),
                      border: Border.all(
                        color: RedesignColors.text,
                        width: 2.w,
                      ),
                    ),
                  ),
                ),
              Positioned.fill(
                left: 3.5.w,
                right: 3.5.w,
                top: 3.5.w,
                bottom: 3.5.w,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    color: isMissed
                        ? const Color(0xFFFEF2F2)
                        : isFrozen
                        ? const Color(0xFFFEF3C7)
                        : StreakColors.grey,
                    gradient: isStreak
                        ? LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: state == StreakDayState.today
                                ? const <Color>[
                                    StreakColors.main,
                                    Color(0xFFD9480F),
                                  ]
                                : const <Color>[
                                    StreakColors.dark,
                                    StreakColors.main,
                                  ],
                          )
                        : null,
                    border: isMissed
                        ? Border.all(color: const Color(0xFFF87171), width: 2.w)
                        : isFrozen
                        ? Border.all(color: const Color(0xFFF59E0B))
                        : null,
                    boxShadow: isStreak
                        ? <BoxShadow>[
                            BoxShadow(
                              color: StreakColors.dark,
                              offset: Offset(0, 1.5.w),
                            ),
                          ]
                        : null,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      Text(
                        '$day',
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: isStreak
                              ? Colors.white
                              : isMissed
                              ? StreakColors.missed
                              : isFrozen
                              ? StreakColors.dark
                              : RedesignColors.mutedText,
                        ),
                      ),
                      if (isStreak)
                        Positioned(
                          bottom: 4.w,
                          child: Container(
                            width: 4.w,
                            height: 4.w,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFEDD5),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (isMissed)
                Positioned(top: -3.w, right: -3.w, child: const _MissedBadge()),
            ],
          ),
        ),
      ),
    );
  }
}

class _MissedBadge extends StatelessWidget {
  const _MissedBadge();

  @override
  Widget build(BuildContext context) => Container(
    width: 17.w,
    height: 17.w,
    decoration: BoxDecoration(
      color: const Color(0xFFDC2626),
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white),
    ),
    child: Icon(Icons.priority_high_rounded, size: 11.w, color: Colors.white),
  );
}

class _PickerChip extends StatelessWidget {
  const _PickerChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.hasActivity = false,
    this.color = StreakColors.grey,
    this.verticalPadding = 9,
  });

  final String label;
  final bool isSelected;
  final bool hasActivity;
  final Color color;
  final double verticalPadding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isHighlighted = hasActivity && !isSelected;

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected
            ? StreakColors.main
            : isHighlighted
            ? StreakColors.pale
            : color,
        shape: StadiumBorder(
          side: BorderSide(
            color: isSelected
                ? StreakColors.dark
                : isHighlighted
                ? const Color(0xFFFDBA74)
                : StreakColors.greyEdge,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: verticalPadding.w,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12.sp,
                      height: 1.5,
                      letterSpacing: 0.3,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : RedesignColors.text,
                    ),
                  ),
                  if (isHighlighted) ...<Widget>[
                    SizedBox(width: 6.w),
                    Container(
                      width: 6.w,
                      height: 6.w,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEA580C),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
