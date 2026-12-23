import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../cefr_style.dart';
import '../controllers/cefr_test_controller.dart';
import 'widgets/cefr_common.dart';

/// "Italian CEFR Level Test" – the two stages before starting.
class CefrTestIntroView extends StatelessWidget {
  const CefrTestIntroView({super.key});

  @override
  Widget build(BuildContext context) {
    final CefrTestController c = cefrFind(CefrTestController.new);
    return CefrScaffold(
      top: const CefrTopBar(title: 'CEFR A0–B1 · ~8–10 mins'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(height: 18.h),
          Text('Italian CEFR Level Test', style: PlText.title(size: 24)),
          SizedBox(height: 22.h),
          const _StageCard(
            stage: 'STAGE 01',
            title: 'AI Speaking',
            icon: Icons.mic_none_rounded,
            tone: CefrTone.purple,
            time: '~3–4 mins',
          ),
          SizedBox(height: 12.h),
          const _StageCard(
            stage: 'STAGE 02',
            title: 'Language Questions',
            icon: Icons.translate_rounded,
            tone: CefrTone.blue,
            time: '~5–6 mins',
          ),
        ],
      ),
      bottom: PlButton(label: 'Start Level Test', onTap: c.startSpeaking),
    );
  }
}

class _StageCard extends StatelessWidget {
  const _StageCard({
    required this.stage,
    required this.title,
    required this.icon,
    required this.tone,
    required this.time,
  });

  final String stage;
  final String title;
  final IconData icon;
  final CefrTone tone;
  final String time;

  @override
  Widget build(BuildContext context) {
    return PlCard(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
      child: Row(
        children: <Widget>[
          CefrIconBox(icon, tone: tone, size: 40),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(stage, style: PlText.label(color: tone.text, size: 8.5)),
                SizedBox(height: 2.h),
                Text(
                  title,
                  style: PlText.body(size: 13.5, weight: FontWeight.w800),
                ),
              ],
            ),
          ),
          CefrToneChip(time, tone: tone, size: 9.5),
        ],
      ),
    );
  }
}
