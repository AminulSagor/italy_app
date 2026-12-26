import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../data/cils_dummy_data.dart';
import 'widgets/cils_common.dart';

/// "Attempt History" list with filter chips.
class CilsHistoryView extends StatefulWidget {
  const CilsHistoryView({super.key});

  @override
  State<CilsHistoryView> createState() => _CilsHistoryViewState();
}

class _CilsHistoryViewState extends State<CilsHistoryView> {
  int filter = 0;

  @override
  Widget build(BuildContext context) {
    final List<CilsAttempt> all = CilsDummyData.attempts;
    final List<CilsAttempt> shown = switch (filter) {
      1 => all.where((CilsAttempt a) => a.score >= 60).toList(),
      2 => all.where((CilsAttempt a) => a.label == 'NEEDS REVIEW').toList(),
      _ => all,
    };
    return CefrScaffold(
      top: const CefrTopBar(title: 'Attempt History', showHelp: false),
      body: Column(
        children: <Widget>[
          CefrHeroCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'CILS A2 · ALL MOCK EXAMS',
                            style: PlText.label(
                              color: PlColors.limeSoft,
                              size: 8,
                            ),
                          ),
                          Text(
                            '5 Past Attempts',
                            style: PlText.title(color: Colors.white, size: 18),
                          ),
                        ],
                      ),
                    ),
                    const CefrToneChip(
                      '+30 pts',
                      tone: CefrTone.yellow,
                      icon: Icons.trending_up_rounded,
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Row(
                  children: <Widget>[
                    for (final (String, String) s in <(String, String)>[
                      ('BEST SCORE', '82/100'),
                      ('AVERAGE', '63/100'),
                      ('PASS RATE', '40%'),
                    ]) ...<Widget>[
                      Expanded(
                        child: Container(
                          margin: EdgeInsets.only(
                            right: s.$1 == 'PASS RATE' ? 0 : 6.w,
                          ),
                          padding: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                s.$1,
                                style: PlText.label(
                                  color: PlColors.limeSoft,
                                  size: 7,
                                ),
                              ),
                              Text(
                                s.$2,
                                style: PlText.title(
                                  color: Colors.white,
                                  size: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Wrap(
            runSpacing: 6.h,
            children: <Widget>[
              for (final (int, String) f in <(int, String)>[
                (0, 'All (5)'),
                (1, 'Passed (2)'),
                (2, 'Needs Review (3)'),
              ]) ...<Widget>[
                GestureDetector(
                  onTap: () => setState(() => filter = f.$1),
                  child: Container(
                    margin: EdgeInsets.only(right: 6.w),
                    padding: EdgeInsets.symmetric(
                      horizontal: 11.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: filter == f.$1 ? PlColors.darkGreen : Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: filter == f.$1
                            ? PlColors.darkGreen
                            : PlColors.border,
                      ),
                    ),
                    child: Text(
                      f.$2,
                      style: PlText.body(
                        size: 10.5,
                        weight: FontWeight.w700,
                        color: filter == f.$1 ? Colors.white : PlColors.text,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: 12.h),
          for (final CilsAttempt a in shown) _AttemptCard(a),
          const CilsFooterNote(),
        ],
      ),
    );
  }
}

class _AttemptCard extends StatelessWidget {
  const _AttemptCard(this.a);

  final CilsAttempt a;

  @override
  Widget build(BuildContext context) {
    final bool latest = a.label == 'LATEST';
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(10.w),
      decoration: plChunky(
        fill: latest ? CefrColors.paleCard : Colors.white,
        border: a.tone.border,
        shadow: a.tone.border,
        radius: 16,
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 30.w,
                height: 30.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: a.tone.text,
                ),
                child: Icon(
                  switch (a.label) {
                    'LATEST' || 'PASSED' => Icons.check_rounded,
                    'BASELINE' => Icons.eco_rounded,
                    _ => Icons.flag_rounded,
                  },
                  size: 16.sp,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          a.date,
                          style: PlText.body(
                            size: 12.5,
                            weight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: CefrToneChip(
                              a.label,
                              tone: a.tone,
                              size: 7.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(a.subtitle, style: PlText.caption(size: 10)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text.rich(
                    TextSpan(
                      children: <TextSpan>[
                        TextSpan(
                          text: '${a.score}',
                          style: PlText.title(size: 16, color: a.tone.text),
                        ),
                        TextSpan(text: '/100', style: PlText.caption(size: 9)),
                      ],
                    ),
                  ),
                  Text(a.delta, style: PlText.caption(size: 9)),
                ],
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: <Widget>[
              for (int i = 0; i < 4; i++)
                Expanded(
                  flex: a.split[i],
                  child: Container(
                    height: 6.h,
                    margin: EdgeInsets.only(right: 2.w),
                    decoration: BoxDecoration(
                      color: CilsDummyData.sections[i].solid,
                      borderRadius: BorderRadius.circular(3.r),
                    ),
                  ),
                ),
              Expanded(
                flex: 12 - a.split.reduce((int x, int y) => x + y),
                child: Container(
                  height: 6.h,
                  decoration: BoxDecoration(
                    color: PlColors.track,
                    borderRadius: BorderRadius.circular(3.r),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Row(
            children: <Widget>[
              for (final CilsSection s in CilsDummyData.sections)
                Expanded(
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 6.w,
                        height: 6.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: s.solid,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Flexible(
                        child: Text(
                          s.english[0] + s.english.substring(1).toLowerCase(),
                          overflow: TextOverflow.ellipsis,
                          style: PlText.caption(size: 8.5),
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
