import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/cils_exam_controller.dart';
import '../data/cils_dummy_data.dart';
import 'widgets/cils_common.dart';

/// "Results and Review Status": pending review, passed and failed designs.
/// The refresh button cycles between the three (dummy data).
class CilsResultsView extends StatelessWidget {
  const CilsResultsView({super.key});

  @override
  Widget build(BuildContext context) {
    final CilsExamController c = cilsCtrl();
    return Obx(() {
      final CilsResultState state = c.resultState.value;
      final bool pending = state == CilsResultState.pending;
      final bool failed = state == CilsResultState.failed;
      final Set<int> open = Set<int>.of(c.expanded);
      final List<CilsSectionResult> results = <CilsSectionResult>[
        if (failed)
          CilsDummyData.failedListening
        else
          CilsDummyData.passedResults[0],
        ...CilsDummyData.passedResults.sublist(1),
      ];
      final int total = results.fold(
        0,
        (int a, CilsSectionResult r) => a + r.score,
      );
      return CefrScaffold(
        top: SizedBox(
          height: 44.h,
          child: Row(
            children: <Widget>[
              PlCircleButton(icon: Icons.close_rounded, onTap: c.backToCenter),
              Expanded(
                child: Center(
                  child: CefrToneChip(
                    pending ? 'Attempt 1' : 'Tentativo 1',
                    size: 9,
                    bordered: true,
                  ),
                ),
              ),
              PlCircleButton(
                icon: Icons.refresh_rounded,
                onTap: c.cycleResults,
              ),
            ],
          ),
        ),
        body: Column(
          children: <Widget>[
            Column(
              children: <Widget>[
                Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: plChunky(
                    fill: CefrColors.paleCard,
                    border: PlColors.paleGreenBorder,
                    shadow: PlColors.paleGreenBorder,
                    radius: 14,
                    depth: 2,
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 24.w,
                        height: 24.w,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: PlColors.darkGreen,
                        ),
                        child: Icon(
                          Icons.school_rounded,
                          size: 13.sp,
                          color: PlColors.lime,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              pending ? 'EXAM TRACK' : 'PERCORSO D’ESAME',
                              style: PlText.label(
                                color: PlColors.mutedText,
                                size: 7.5,
                              ),
                            ),
                            Text(
                              pending
                                  ? 'CILS A2 Preparation Course'
                                  : 'Corso di preparazione CILS A2',
                              style: PlText.body(
                                size: 12,
                                weight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const CefrToneChip('A2', size: 8.5, bordered: true),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),
                CefrHeroCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const CilsHeroIcon(Icons.emoji_events_rounded),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 10.sp,
                                  color: PlColors.lime,
                                ),
                                SizedBox(width: 3.w),
                                Text(
                                  pending
                                      ? 'SUBMISSION RECEIVED'
                                      : 'PROVA INVIATA',
                                  style: PlText.label(
                                    color: PlColors.limeSoft,
                                    size: 7.5,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              pending
                                  ? 'Results &\nreview status'
                                  : 'Risultati e stato\ndi revisione',
                              style: PlText.title(
                                color: Colors.white,
                                size: 17,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              pending
                                  ? 'Unofficial practice estimate — not an official CILS result.'
                                  : 'Stima non ufficiale della simulazione — non è un risultato ufficiale CILS.',
                              style: PlText.caption(
                                size: 10,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: plChunky(radius: 16, depth: 3),
                  child: Row(
                    children: <Widget>[
                      for (int i = 0; i < 4; i++) ...<Widget>[
                        if (i > 0) SizedBox(width: 6.w),
                        Expanded(
                          child: _SectionTile(
                            section: CilsDummyData.sections[i],
                            tone: failed && i == 0
                                ? CefrTone.red
                                : pending && i >= 2
                                ? CefrTone.peach
                                : CefrTone.green,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!pending) ...<Widget>[
                  SizedBox(height: 10.h),
                  _TotalCard(total: total, failed: failed),
                ],
                SizedBox(height: 10.h),
                for (int i = 0; i < 4; i++)
                  _ResultCard(
                    index: i,
                    result: results[i],
                    pending: pending && i >= 2,
                    failed: failed && i == 0,
                    open: open.contains(i) || (pending && i == 3),
                    onTap: () => c.toggleExpanded(i),
                  ),
              ],
            ),
          ],
        ),
        bottom: PlButton(
          label: pending ? 'Return to Exam Center' : 'Torna al Centro Esami',
          onTap: c.backToCenter,
        ),
      );
    });
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({required this.section, required this.tone});

  final CilsSection section;
  final CefrTone tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        color: tone == CefrTone.green ? CefrColors.paleCard : tone.fill,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 26.w,
            height: 26.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tone == CefrTone.peach ? PlColors.orange : Colors.white,
              border: Border.all(color: tone.border),
            ),
            child: Icon(
              section.icon,
              size: 13.sp,
              color: tone == CefrTone.peach ? Colors.white : tone.text,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            section.name,
            style: PlText.body(
              size: 9,
              weight: FontWeight.w700,
              color: tone == CefrTone.red ? PlColors.red : PlColors.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.value, required this.color, this.size = 46});

  final double value;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size.w,
      height: size.w,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: value,
              strokeWidth: 4,
              backgroundColor: color.withValues(alpha: 0.15),
              color: color,
              strokeCap: StrokeCap.round,
            ),
          ),
          Text(
            '${(value * 100).round()}%',
            style: PlText.body(
              size: size * 0.24,
              weight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.total, required this.failed});

  final int total;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final int above = total - 29;
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: plChunky(
        border: PlColors.darkGreen,
        shadow: PlColors.limeShadow,
        radius: 18,
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              _Ring(value: total / 48, color: PlColors.darkGreen, size: 50),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'PUNTEGGIO TOTALE',
                      style: PlText.label(color: PlColors.darkGreen, size: 8.5),
                    ),
                    Text.rich(
                      TextSpan(
                        children: <TextSpan>[
                          TextSpan(
                            text: '$total',
                            style: PlText.title(size: 22),
                          ),
                          TextSpan(
                            text: ' / 48',
                            style: PlText.body(
                              size: 11,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (failed)
                      const CefrToneChip(
                        '1 SEZIONE NON SUPERATA',
                        tone: CefrTone.red,
                        size: 7.5,
                      ),
                  ],
                ),
              ),
              if (!failed) const PlTag('SUPERATO · A2'),
            ],
          ),
          SizedBox(height: 10.h),
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: CefrColors.paleCard,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: PlColors.paleGreenBorder),
            ),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Soglia minima: 29 / 48',
                        style: PlText.body(size: 10, weight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      '+$above pt sopra la soglia',
                      style: PlText.body(
                        size: 10,
                        weight: FontWeight.w700,
                        color: PlColors.darkGreen,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4.r),
                  child: LinearProgressIndicator(
                    value: total / 48,
                    minHeight: 6.h,
                    backgroundColor: PlColors.track,
                    color: PlColors.darkGreen,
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

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.index,
    required this.result,
    required this.pending,
    required this.failed,
    required this.open,
    required this.onTap,
  });

  final int index;
  final CilsSectionResult result;
  final bool pending;
  final bool failed;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final CilsSection s = CilsDummyData.sections[index];
    final Color accent = failed ? PlColors.red : PlColors.darkGreen;
    final double pct = result.score / 12;
    final String grade = pct >= 0.8 ? 'OTTIMO' : 'IN LINEA';
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      decoration: plChunky(
        border: failed
            ? PlColors.red
            : open && !pending
            ? PlColors.darkGreen
            : PlColors.border,
        shadow: failed
            ? PlColors.redBorder
            : open && !pending
            ? PlColors.limeShadow
            : PlColors.borderShadow,
        radius: 16,
      ),
      child: Column(
        children: <Widget>[
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16.r),
            child: Padding(
              padding: EdgeInsets.all(10.w),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 26.w,
                    height: 26.w,
                    decoration: BoxDecoration(
                      color: failed
                          ? PlColors.redSoft
                          : pending
                          ? PlColors.peach
                          : PlColors.paleGreen,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      s.icon,
                      size: 14.sp,
                      color: failed
                          ? PlColors.red
                          : pending
                          ? PlColors.orange
                          : PlColors.darkGreen,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          s.name,
                          style: PlText.body(size: 12, weight: FontWeight.w800),
                        ),
                        if (failed)
                          const CefrToneChip(
                            'DA MIGLIORARE',
                            tone: CefrTone.red,
                            size: 7,
                          ),
                        Text(
                          result.auto
                              ? 'Valutazione automatica · Parte 1 e 2'
                              : 'Valutato · Parte 1 e 2',
                          style: PlText.caption(size: 9.5),
                        ),
                      ],
                    ),
                  ),
                  if (pending)
                    const CefrToneChip(
                      'In attesa di revisione',
                      tone: CefrTone.peach,
                      size: 8,
                    )
                  else
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (failed) ...<Widget>[
                            Icon(
                              Icons.error_rounded,
                              size: 10.sp,
                              color: Colors.white,
                            ),
                            SizedBox(width: 3.w),
                          ],
                          Text(
                            '${result.score} / 12',
                            style: PlText.label(color: Colors.white, size: 9),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(width: 4.w),
                  Icon(
                    open
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 18.sp,
                    color: PlColors.mutedText,
                  ),
                ],
              ),
            ),
          ),
          if (open)
            Padding(
              padding: EdgeInsets.fromLTRB(10.w, 0, 10.w, 10.h),
              child: pending
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Divider(height: 1, color: PlColors.track),
                        SizedBox(height: 8.h),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                'GRIGLIA DI VALUTAZIONE',
                                style: PlText.label(
                                  color: PlColors.darkGreen,
                                  size: 8,
                                ),
                              ),
                            ),
                            Text(
                              'In sospeso',
                              style: PlText.caption(size: 9.5),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Inviato per la valutazione su completamento del compito, fluidità e '
                          'grammatica A2 tra dialogo e monologo. Il punteggio si aggiornerà '
                          'automaticamente qui dopo la revisione.',
                          style: PlText.body(
                            size: 10,
                            color: PlColors.mutedText,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (failed) ...<Widget>[
                          Container(
                            padding: EdgeInsets.all(9.w),
                            decoration: BoxDecoration(
                              color: PlColors.redSoft,
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(color: PlColors.redBorder),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Icon(
                                  Icons.warning_rounded,
                                  size: 14.sp,
                                  color: PlColors.red,
                                ),
                                SizedBox(width: 6.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        'SEZIONE NON SUPERATA · SOTTO LA SOGLIA DEL 60%',
                                        style: PlText.label(
                                          color: PlColors.red,
                                          size: 8,
                                        ),
                                      ),
                                      SizedBox(height: 2.h),
                                      Text(
                                        'Da migliorare: 4/12 (33%) è sotto il minimo di 8/12 richiesto per superare l’Ascolto.',
                                        style: PlText.body(
                                          size: 9.5,
                                          color: PlColors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 8.h),
                        ],
                        Container(
                          padding: EdgeInsets.all(9.w),
                          decoration: BoxDecoration(
                            color: failed
                                ? const Color(0xFFFFF5F3)
                                : CefrColors.paleCard,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: failed
                                  ? PlColors.redBorder
                                  : PlColors.paleGreenBorder,
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              _Ring(value: pct, color: accent, size: 40),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Text(
                                            failed
                                                ? 'PUNTEGGIO'
                                                : 'PUNTEGGIO SEZIONE',
                                            style: PlText.label(
                                              color: accent,
                                              size: 8,
                                            ),
                                          ),
                                        ),
                                        CefrToneChip(
                                          failed ? 'DA MIGLIORARE' : grade,
                                          tone: failed
                                              ? CefrTone.red
                                              : CefrTone.green,
                                          size: 7.5,
                                          bordered: true,
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 5.h),
                                    Wrap(
                                      spacing: 5.w,
                                      runSpacing: 4.h,
                                      children: <Widget>[
                                        PlPill('Parte 1: ${result.p1}/6'),
                                        PlPill('Parte 2: ${result.p2}/6'),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (result.feedback.isNotEmpty) ...<Widget>[
                          SizedBox(height: 8.h),
                          Text(
                            result.feedback,
                            style: PlText.body(
                              size: 10,
                              color: PlColors.mutedText,
                            ),
                          ),
                        ],
                        if (result.rubric.isNotEmpty) ...<Widget>[
                          SizedBox(height: 8.h),
                          Container(
                            padding: EdgeInsets.all(9.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7F7F5),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                for (
                                  int r = 0;
                                  r < result.rubric.length;
                                  r++
                                ) ...<Widget>[
                                  if (r > 0)
                                    Divider(
                                      height: 14.h,
                                      color: PlColors.border,
                                    ),
                                  Text(
                                    result.rubric[r].$1,
                                    style: PlText.label(
                                      color: PlColors.darkGreen,
                                      size: 8,
                                    ),
                                  ),
                                  SizedBox(height: 3.h),
                                  Text(
                                    result.rubric[r].$2,
                                    style: PlText.body(size: 10),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
        ],
      ),
    );
  }
}
