import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../controllers/cils_exam_controller.dart';
import '../../data/cils_dummy_data.dart';
import '../widgets/cils_common.dart';

const List<String> _letters = <String>['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'];

/// Dark audio strip inside the listening instruction card (plays once only).
class _AudioStrip extends StatelessWidget {
  const _AudioStrip({
    required this.label,
    required this.time,
    required this.value,
    required this.note,
  });

  final String label;
  final String time;
  final double value;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(9.w),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.graphic_eq_rounded,
                size: 12.sp,
                color: CefrColors.yellow,
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Text(
                  label,
                  style: PlText.body(
                    size: 10,
                    weight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(time, style: PlText.caption(size: 9.5, color: Colors.white)),
            ],
          ),
          SizedBox(height: 6.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(4.r),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 5.h,
              backgroundColor: Colors.white24,
              color: CefrColors.yellow,
            ),
          ),
          SizedBox(height: 6.h),
          Text(note, style: PlText.caption(size: 9, color: Colors.white70)),
        ],
      ),
    );
  }
}

/// Ascolto · Prova 1 — dialogues with A/B/C answers.
class CilsListeningDialogues extends StatelessWidget {
  const CilsListeningDialogues({super.key});

  @override
  Widget build(BuildContext context) {
    final CilsExamController c = cilsCtrl();
    const List<CilsMcq> qs = CilsDummyData.listeningDialogues;
    return Obx(() {
      final Map<String, int> _ = Map<String, int>.of(c.answers);
      return Column(
        children: <Widget>[
          CilsProgressRow(
            label: '${c.answeredIn(qs.length) + 2} risposte su 6',
            value: (c.answeredIn(qs.length) + 2) / 6,
          ),
          SizedBox(height: 10.h),
          const CilsInstructionCard(
            icon: Icons.headphones_rounded,
            title: 'Ascolta i dialoghi e scegli A, B o C',
            body:
                'Ascolterai 6 brevi dialoghi. Completa ogni frase scegliendo fra le tre proposte.',
            child: _AudioStrip(
              label: 'Dialogo',
              time: '06:40 / 10:00',
              value: 0.66,
              note:
                  'Un solo audio per tutta la Prova 1: ogni dialogo si ascolta due volte, con '
                  'pause già incluse. L’audio non si ferma e non si ripete.',
            ),
          ),
          SizedBox(height: 12.h),
          for (int i = 0; i < qs.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: CilsQuestionCard(
                number: i + 1,
                prompt: qs[i].prompt,
                tone: i == 2 ? CefrTone.peach : CefrTone.green,
                child: qs[i].inline
                    ? Row(
                        children: <Widget>[
                          for (
                            int o = 0;
                            o < qs[i].options.length;
                            o++
                          ) ...<Widget>[
                            if (o > 0) SizedBox(width: 6.w),
                            Expanded(
                              child: CefrSelectTile(
                                selected: c.answerOf(i) == o,
                                onTap: () => c.answer(i, o),
                                radius: 12,
                                minHeight: 40,
                                padding: EdgeInsets.symmetric(vertical: 6.h),
                                child: Column(
                                  children: <Widget>[
                                    Text(
                                      _letters[o],
                                      style: PlText.label(
                                        color: PlColors.mutedText,
                                        size: 8,
                                      ),
                                    ),
                                    Text(
                                      qs[i].options[o],
                                      style: PlText.body(
                                        size: 11,
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      )
                    : Column(
                        children: <Widget>[
                          for (int o = 0; o < qs[i].options.length; o++)
                            CilsOptionRow(
                              letter: _letters[o],
                              text: qs[i].options[o],
                              selected: c.answerOf(i) == o,
                              onTap: () => c.answer(i, o),
                            ),
                        ],
                      ),
              ),
            ),
        ],
      );
    });
  }
}

/// Ascolto · Prova 2 — announcements, choose the sentence you heard.
class CilsListeningAnnouncements extends StatelessWidget {
  const CilsListeningAnnouncements({super.key});

  @override
  Widget build(BuildContext context) {
    final CilsExamController c = cilsCtrl();
    const List<CilsMcq> qs = CilsDummyData.listeningAnnouncements;
    return Obx(() {
      final Map<String, int> _ = Map<String, int>.of(c.answers);
      return Column(
        children: <Widget>[
          CilsProgressRow(
            label: '${c.answeredIn(qs.length)} risposte su 6',
            value: c.answeredIn(qs.length) / 6,
          ),
          SizedBox(height: 10.h),
          const CilsInstructionCard(
            icon: Icons.headphones_rounded,
            title: 'Quale frase hai sentito?',
            body:
                'Ascolta i 6 brevi annunci. Per ogni annuncio leggi le frasi A e B e scegli '
                'l’informazione presente nel testo.',
            child: _AudioStrip(
              label: 'Annuncio 2 di 6',
              time: '03:05 / 10:00',
              value: 0.3,
              note:
                  'Un unico audio per tutte le prove. Ascolta gli annunci due volte con le '
                  'pause incluse. L’audio non si ferma e non si ripete.',
            ),
          ),
          SizedBox(height: 12.h),
          for (int i = 0; i < qs.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: CilsQuestionCard(
                number: i + 1,
                prompt: qs[i].prompt,
                highlight: i == 1,
                badge: i == 1 ? 'In ascolto ora' : null,
                tone: i >= 2 ? CefrTone.peach : CefrTone.green,
                child: Column(
                  children: <Widget>[
                    for (int o = 0; o < qs[i].options.length; o++)
                      CilsOptionRow(
                        letter: _letters[o],
                        text: qs[i].options[o],
                        selected: c.answerOf(i) == o,
                        onTap: () => c.answer(i, o),
                      ),
                  ],
                ),
              ),
            ),
        ],
      );
    });
  }
}

/// Lettura · Prova 1 — cloze text with a word bank.
class CilsReadingCloze extends StatelessWidget {
  const CilsReadingCloze({super.key});

  @override
  Widget build(BuildContext context) {
    final CilsExamController c = cilsCtrl();
    return Obx(() {
      final Map<int, String> gaps = Map<int, String>.of(c.gaps);
      final int active = c.activeGap.value;
      final List<InlineSpan> spans = <InlineSpan>[];
      final RegExp re = RegExp(r'\{(\d)\}');
      int last = 0;
      for (final RegExpMatch m in re.allMatches(CilsDummyData.clozeText)) {
        spans.add(
          TextSpan(text: CilsDummyData.clozeText.substring(last, m.start)),
        );
        final int g = int.parse(m.group(1)!);
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: _Gap(
              number: g,
              word: g == 0 ? CilsDummyData.clozeExample : gaps[g],
              active: g == active,
              example: g == 0,
              onTap: g == 0 ? null : () => c.clearGap(g),
            ),
          ),
        );
        last = m.end;
      }
      spans.add(TextSpan(text: CilsDummyData.clozeText.substring(last)));
      return Column(
        children: <Widget>[
          CilsProgressRow(
            label: '${gaps.length} spazi su 6 completati',
            value: gaps.length / 6,
          ),
          SizedBox(height: 10.h),
          const CilsInstructionCard(
            icon: Icons.menu_book_rounded,
            title: 'Completa il testo',
            body:
                'Tocca uno spazio vuoto, poi tocca una parola. Lo spazio (0) è un esempio. '
                'Ci sono 3 parole che non devi usare.',
          ),
          SizedBox(height: 12.h),
          PlCard(
            radius: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  CilsDummyData.clozeTitle,
                  style: PlText.body(size: 12.5, weight: FontWeight.w800),
                ),
                SizedBox(height: 6.h),
                Text.rich(
                  TextSpan(children: spans),
                  style: PlText.body(size: 11.5, height: 2.1),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          PlCard(
            radius: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Parole da usare',
                        style: PlText.body(size: 11.5, weight: FontWeight.w800),
                      ),
                    ),
                    const CefrToneChip(
                      '9 parole · 3 in più',
                      tone: CefrTone.peach,
                      size: 8,
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Wrap(
                  spacing: 6.w,
                  runSpacing: 6.h,
                  children: <Widget>[
                    for (final String w in CilsDummyData.clozeBank)
                      _BankWord(
                        word: w,
                        used: gaps.containsValue(w),
                        onTap: () => c.fillGap(w),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _Gap extends StatelessWidget {
  const _Gap({
    required this.number,
    required this.word,
    required this.active,
    required this.example,
    this.onTap,
  });

  final int number;
  final String? word;
  final bool active;
  final bool example;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool filled = word != null && !example;
    final Color fill = example
        ? PlColors.chip
        : active
        ? PlColors.peach
        : filled
        ? PlColors.paleGreen
        : Colors.white;
    final Color border = example
        ? PlColors.border
        : active
        ? PlColors.orange
        : filled
        ? PlColors.darkGreen
        : PlColors.border;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 2.w),
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: border, width: 1.3),
        ),
        child: Text(
          '($number) ${word ?? '____'}',
          style: PlText.body(
            size: 10.5,
            weight: FontWeight.w700,
            color: filled ? PlColors.darkGreen : PlColors.text,
          ),
        ),
      ),
    );
  }
}

class _BankWord extends StatelessWidget {
  const _BankWord({
    required this.word,
    required this.used,
    required this.onTap,
  });

  final String word;
  final bool used;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: used ? null : onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 6.h),
        decoration: plChunky(
          fill: used ? PlColors.chip : Colors.white,
          border: PlColors.border,
          shadow: used ? PlColors.chip : PlColors.borderShadow,
          radius: 20,
          depth: used ? 0 : 2,
        ),
        child: Text(
          word,
          style: PlText.body(
            size: 11,
            weight: FontWeight.w700,
            color: used ? PlColors.faintText : PlColors.text,
          ),
        ),
      ),
    );
  }
}

/// Lettura · Prova 2 — match each text with a sentence A–H.
class CilsReadingMatch extends StatelessWidget {
  const CilsReadingMatch({super.key});

  @override
  Widget build(BuildContext context) {
    final CilsExamController c = cilsCtrl();
    const List<String> texts = CilsDummyData.matchTexts;
    return Obx(() {
      final Map<String, int> answers = Map<String, int>.of(c.answers);
      final Set<int> used = <int>{
        for (int i = 0; i < texts.length; i++)
          if (answers[c.key(i)] != null) answers[c.key(i)]!,
      };
      return Column(
        children: <Widget>[
          CilsProgressRow(
            label: '${c.answeredIn(texts.length)} abbinamenti su 6',
            value: c.answeredIn(texts.length) / 6,
          ),
          SizedBox(height: 10.h),
          const CilsInstructionCard(
            icon: Icons.extension_rounded,
            title: 'Abbina ogni testo alla sua continuazione',
            body:
                'Leggi i testi da 1 a 6. Per ogni testo scegli tra A e H la frase che lo '
                'completa. Ci sono 2 frasi che non devi usare.',
          ),
          SizedBox(height: 12.h),
          PlCard(
            radius: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Frasi A–H',
                  style: PlText.body(size: 12, weight: FontWeight.w800),
                ),
                SizedBox(height: 8.h),
                for (int i = 0; i < CilsDummyData.matchPhrases.length; i++)
                  Padding(
                    padding: EdgeInsets.only(bottom: 6.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(
                          width: 16.w,
                          child: Text(
                            _letters[i],
                            style: PlText.body(
                              size: 10.5,
                              weight: FontWeight.w800,
                              color: PlColors.darkGreen,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            CilsDummyData.matchPhrases[i],
                            style: PlText.body(size: 10.5),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          for (int i = 0; i < texts.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: CilsQuestionCard(
                number: i + 1,
                prompt: texts[i],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    for (int o = 0; o < _letters.length; o++)
                      _LetterBubble(
                        letter: _letters[o],
                        selected: answers[c.key(i)] == o,
                        taken: used.contains(o) && answers[c.key(i)] != o,
                        onTap: () => c.answer(i, o),
                      ),
                  ],
                ),
              ),
            ),
        ],
      );
    });
  }
}

class _LetterBubble extends StatelessWidget {
  const _LetterBubble({
    required this.letter,
    required this.selected,
    required this.taken,
    required this.onTap,
  });

  final String letter;
  final bool selected;
  final bool taken;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30.w,
        height: 30.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected
              ? PlColors.darkGreen
              : taken
              ? PlColors.chip
              : Colors.white,
          border: Border.all(
            color: selected ? PlColors.darkGreen : PlColors.border,
            width: 1.3,
          ),
        ),
        child: Text(
          letter,
          style: PlText.body(
            size: 11,
            weight: FontWeight.w800,
            color: selected
                ? Colors.white
                : taken
                ? PlColors.faintText
                : PlColors.text,
          ),
        ),
      ),
    );
  }
}
