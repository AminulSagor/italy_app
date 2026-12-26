import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/cils_exam_controller.dart';
import '../data/cils_dummy_data.dart';
import 'runners/cils_listening_reading.dart';
import 'runners/cils_writing_oral.dart';
import 'widgets/cils_common.dart';

/// One screen that hosts every section runner (Ascolto, Lettura, Scrittura,
/// Orale) and both of their parts.
class CilsRunnerView extends StatelessWidget {
  const CilsRunnerView({super.key});

  static const List<String> _timers = <String>[
    '18:42',
    '22:40',
    '22:40',
    '01:50',
  ];

  @override
  Widget build(BuildContext context) {
    final CilsExamController c = cilsCtrl();
    return Obx(() {
      final int s = c.section.value;
      final int p = c.part.value;
      final CilsSection section = c.currentSection;
      return Scaffold(
        backgroundColor: PlColors.background,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                child: Column(
                  children: <Widget>[
                    SizedBox(
                      height: 50.h,
                      child: Row(
                        children: <Widget>[
                          PlCircleButton(
                            icon: Icons.close_rounded,
                            onTap: Get.back,
                          ),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Text(
                                  section.title,
                                  style: PlText.body(
                                    size: 13,
                                    weight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Sezione ${s + 1} di 4',
                                  style: PlText.caption(size: 9.5),
                                ),
                              ],
                            ),
                          ),
                          CilsTimerPill(_timers[s]),
                        ],
                      ),
                    ),
                    SizedBox(height: 8.h),
                    CilsSegmentTabs(
                      labels: <String>[
                        if (s == 3 && p == 1)
                          '${section.partNames[0]} ✓'
                        else
                          section.partNames[0],
                        section.partNames[1],
                      ],
                      index: p,
                      onTap: c.setPart,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  key: ValueKey<String>('runner-$s-$p'),
                  padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 16.h),
                  child: switch ((s, p)) {
                    (0, 0) => const CilsListeningDialogues(),
                    (0, _) => const CilsListeningAnnouncements(),
                    (1, 0) => const CilsReadingCloze(),
                    (1, _) => const CilsReadingMatch(),
                    (2, 0) => const CilsWritingImage(),
                    (2, _) => const CilsWritingReplies(),
                    (_, 0) => const CilsOralDialogue(),
                    _ => const CilsOralMonologue(),
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 10.h),
                child: _RunnerBottom(c: c),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _RunnerBottom extends StatelessWidget {
  const _RunnerBottom({required this.c});

  final CilsExamController c;

  @override
  Widget build(BuildContext context) {
    final int s = c.section.value;
    final int p = c.part.value;
    void toPart2() => c.setPart(1);
    if (s == 3) {
      if (p == 0) {
        if (!c.dialogStarted.value) {
          return CefrContinueButton(
            enabled: c.situation.value >= 0,
            label: 'Inizia il dialogo',
            helper:
                'Seleziona una situazione qui sopra per attivare il pulsante e iniziare.',
            onTap: () => c.dialogStarted.value = true,
          );
        }
        return CefrContinueButton(
          enabled: true,
          label: 'Vai alla Prova 2 · Monologo',
          helper:
              'Dopo 2–3 minuti l’impiegato saluta e il dialogo finisce. Poi inizia la '
              'Prova 2: parli da solo per circa 1 minuto e mezzo.',
          onTap: toPart2,
        );
      }
      return CefrContinueButton(
        enabled: true,
        label: 'Termina l’esame e vedi i risultati',
        helper:
            'Dopo circa 1 minuto e mezzo l’esaminatore ti ringrazia e l’esame finisce.',
        onTap: c.finishExam,
      );
    }
    final String label = switch ((s, p)) {
      (0, _) => 'Salva e continua',
      (1, 0) => 'Vai alla Prova 2 · Abbinamento',
      (1, _) => 'Termina la lettura',
      (2, 0) => 'Vai alla Prova 2 · 3 messaggi',
      _ => 'Termina la produzione scritta',
    };
    return PlButton(label: label, onTap: p == 0 ? toPart2 : showCilsCheckpoint);
  }
}
