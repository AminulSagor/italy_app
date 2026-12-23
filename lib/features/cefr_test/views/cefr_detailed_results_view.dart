import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../cefr_style.dart';
import '../data/cefr_dummy_data.dart';
import '../models/cefr_models.dart';
import 'cefr_results_view.dart';
import 'widgets/cefr_common.dart';

/// "Detailed results" – strengths and improvement areas per skill.
class CefrDetailedResultsView extends StatelessWidget {
  const CefrDetailedResultsView({super.key});

  @override
  Widget build(BuildContext context) {
    return CefrScaffold(
      top: CefrTopBar(
        title: 'Detailed Results',
        onHelp: () => showCefrScoringDialog(context),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Detailed results', style: PlText.title(size: 20)),
          SizedBox(height: 4.h),
          Text(
            'Evidence from your spoken conversation and '
            '${CefrDummyData.questions.length} language questions.',
            style: PlText.caption(size: 11),
          ),
          SizedBox(height: 16.h),
          for (final CefrSkillResult s in CefrDummyData.skills)
            Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: _DetailCard(skill: s),
            ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.skill});

  final CefrSkillResult skill;

  @override
  Widget build(BuildContext context) {
    final bool blue = skill.tone == CefrTone.blue;
    return PlCard(
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              CefrIconBox(skill.icon, tone: skill.tone, size: 30),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  skill.name == 'Grammar' ? 'Grammar & syntax' : skill.name,
                  style: PlText.body(size: 13, weight: FontWeight.w800),
                ),
              ),
              CefrToneChip(
                skill.detailLevel,
                tone: blue ? CefrTone.blue : CefrTone.green,
                size: 9,
              ),
            ],
          ),
          SizedBox(height: 10.h),
          CefrProgressBar(
            value: skill.percent,
            color: blue ? CefrColors.blueBar : CefrColors.greenBar,
          ),
          Divider(height: 20.h, color: PlColors.track),
          _Line(
            icon: Icons.check_circle_rounded,
            color: PlColors.darkGreen,
            label: 'Strength:',
            text: skill.strength,
          ),
          SizedBox(height: 8.h),
          _Line(
            icon: Icons.trending_up_rounded,
            color: CefrColors.purple,
            label: 'Improve:',
            text: skill.improve,
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.icon,
    required this.color,
    required this.label,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 14.sp, color: color),
        SizedBox(width: 8.w),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: PlText.body(size: 11.5),
              children: <InlineSpan>[
                TextSpan(
                  text: '$label ',
                  style: PlText.body(size: 11.5, weight: FontWeight.w800),
                ),
                TextSpan(text: text),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
