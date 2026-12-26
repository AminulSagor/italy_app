import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../controllers/cils_exam_controller.dart';
import '../../data/cils_dummy_data.dart';
import '../widgets/cils_common.dart';

/// Placeholder scene picture (no image assets in the dummy design).
class _ScenePicture extends StatelessWidget {
  const _ScenePicture({required this.icon, required this.height, this.child});

  final IconData icon;
  final double height;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height.h,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF8A5A2B), Color(0xFF3B2414)],
        ),
      ),
      child: Stack(
        children: <Widget>[
          Center(
            child: Icon(icon, size: 54.sp, color: Colors.white24),
          ),
          ?child,
        ],
      ),
    );
  }
}

/// Text area card: "LA TUA DESCRIZIONE · SALVATO" + word counter.
class _AnswerBox extends StatefulWidget {
  const _AnswerBox({
    required this.label,
    required this.saved,
    required this.initial,
    required this.onChanged,
    required this.counter,
    this.trailing,
    this.focusNode,
  });

  final String label;
  final String saved;
  final String initial;
  final ValueChanged<String> onChanged;
  final String Function(String) counter;
  final Widget? trailing;
  final FocusNode? focusNode;

  @override
  State<_AnswerBox> createState() => _AnswerBoxState();
}

class _AnswerBoxState extends State<_AnswerBox> {
  late final TextEditingController text = TextEditingController(
    text: widget.initial,
  );

  @override
  void didUpdateWidget(_AnswerBox old) {
    super.didUpdateWidget(old);
    if (old.initial != widget.initial && text.text != widget.initial) {
      text.text = widget.initial;
    }
  }

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: plChunky(
        border: PlColors.darkGreen,
        shadow: PlColors.limeShadow,
        radius: 18,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 6.w,
                height: 6.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: PlColors.darkGreen,
                ),
              ),
              SizedBox(width: 5.w),
              Expanded(
                child: Text(
                  widget.label,
                  style: PlText.label(color: PlColors.darkGreen, size: 8.5),
                ),
              ),
              CefrToneChip(
                widget.saved,
                icon: Icons.check_circle_rounded,
                size: 8,
                bordered: true,
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F5),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: PlColors.border),
            ),
            child: TextField(
              controller: text,
              focusNode: widget.focusNode,
              minLines: 4,
              maxLines: 6,
              onChanged: (String v) {
                widget.onChanged(v);
                setState(() {});
              },
              style: PlText.body(size: 12, height: 1.5),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: 'Scrivi qui…',
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            children: <Widget>[
              CefrToneChip(
                widget.counter(text.text),
                tone: CefrTone.green,
                size: 9,
              ),
              const Spacer(),
              ?widget.trailing,
            ],
          ),
        ],
      ),
    );
  }
}

/// Scrittura · Prova 1 — choose an image and describe it (40–60 words).
/// Focusing the text area switches to the compact writing mode.
class CilsWritingImage extends StatefulWidget {
  const CilsWritingImage({super.key});

  @override
  State<CilsWritingImage> createState() => _CilsWritingImageState();
}

class _CilsWritingImageState extends State<CilsWritingImage> {
  final FocusNode focus = FocusNode();

  @override
  void initState() {
    super.initState();
    focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CilsExamController c = cilsCtrl();
    final bool compact = focus.hasFocus;
    return Obx(() {
      final int chosen = c.imageChoice.value;
      final (String, IconData) img = CilsDummyData.writingImages[chosen];
      return Column(
        children: <Widget>[
          if (compact)
            _ScenePicture(
              icon: img.$2,
              height: 120,
              child: Padding(
                padding: EdgeInsets.all(10.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Align(
                      alignment: Alignment.topRight,
                      child: GestureDetector(
                        onTap: focus.unfocus,
                        child: const PlPill(
                          'Espandi',
                          icon: Icons.open_in_full_rounded,
                          fill: Colors.black38,
                          border: Colors.white38,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Descrivi l’immagine',
                      style: PlText.body(
                        size: 13,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Guarda l’immagine. Scrivi che cosa vedi: il luogo, le persone e che cosa fanno. Scrivi da 40 a 60 parole.',
                      style: PlText.caption(size: 9.5, color: Colors.white),
                    ),
                  ],
                ),
              ),
            )
          else ...<Widget>[
            const CilsInstructionCard(
              icon: Icons.edit_note_rounded,
              title: 'Descrivi l’immagine',
              body:
                  'Guarda l’immagine. Scrivi che cosa vedi: il luogo, le persone e che cosa '
                  'fanno. Scrivi da 40 a 60 parole.',
            ),
            SizedBox(height: 12.h),
            for (int i = 0; i < CilsDummyData.writingImages.length; i++)
              Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: CefrSelectTile(
                  selected: chosen == i,
                  onTap: () => c.imageChoice.value = i,
                  radius: 18,
                  padding: EdgeInsets.all(8.w),
                  child: Column(
                    children: <Widget>[
                      _ScenePicture(
                        icon: CilsDummyData.writingImages[i].$2,
                        height: 120,
                      ),
                      SizedBox(height: 6.h),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              CilsDummyData.writingImages[i].$1,
                              style: PlText.body(
                                size: 11,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Icon(
                            chosen == i
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 16.sp,
                            color: chosen == i
                                ? PlColors.darkGreen
                                : PlColors.faintText,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
          SizedBox(height: 12.h),
          _AnswerBox(
            label: 'LA TUA DESCRIZIONE',
            saved: 'SALVATO',
            initial: c.description.value,
            focusNode: focus,
            onChanged: (String v) => c.description.value = v,
            counter: (String t) => '${c.wordCount(t)} parole',
            trailing: Text(
              'Da 40 a 60 parole',
              style: PlText.caption(size: 9.5),
            ),
          ),
        ],
      );
    });
  }
}

/// Scrittura · Prova 2 — reply to 3 short messages (15–30 words each).
class CilsWritingReplies extends StatefulWidget {
  const CilsWritingReplies({super.key});

  @override
  State<CilsWritingReplies> createState() => _CilsWritingRepliesState();
}

class _CilsWritingRepliesState extends State<CilsWritingReplies> {
  final FocusNode focus = FocusNode();

  @override
  void initState() {
    super.initState();
    focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  Widget _steps(CilsExamController c, {bool onDark = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < 3; i++)
          GestureDetector(
            onTap: () => c.messageIndex.value = i,
            child: Container(
              width: 24.w,
              height: 24.w,
              margin: EdgeInsets.only(left: 5.w),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i == c.messageIndex.value
                    ? (onDark ? CefrColors.yellow : PlColors.darkGreen)
                    : (onDark
                          ? Colors.white.withValues(alpha: 0.15)
                          : Colors.white),
                border: Border.all(
                  color: onDark ? Colors.white38 : PlColors.border,
                ),
              ),
              child: Text(
                '${i + 1}',
                style: PlText.label(
                  color: i == c.messageIndex.value
                      ? (onDark ? PlColors.brown : Colors.white)
                      : (onDark ? Colors.white : PlColors.text),
                  size: 9,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final CilsExamController c = cilsCtrl();
    final bool compact = focus.hasFocus;
    return Obx(() {
      final int m = c.messageIndex.value;
      final CilsMessage msg = CilsDummyData.writingMessages[m];
      final Widget nav = Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _SmallButton('Prec.', m > 0 ? () => c.messageIndex.value-- : null),
          SizedBox(width: 5.w),
          _SmallButton('Succ.', m < 2 ? () => c.messageIndex.value++ : null),
        ],
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (compact)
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
                              'Rispondi a 3 messaggi · ${m + 1} di 3',
                              style: PlText.body(
                                size: 12,
                                weight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              msg.from[0] + msg.from.substring(1).toLowerCase(),
                              style: PlText.caption(
                                size: 9.5,
                                color: PlColors.limeSoft,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _steps(c, onDark: true),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'Leggi ogni messaggio e scrivi una risposta. Scrivi da 15 a 30 parole per ogni risposta.',
                    style: PlText.caption(size: 9.5, color: Colors.white),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(9.w),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Text(
                      msg.text,
                      style: PlText.body(size: 11, color: Colors.white),
                    ),
                  ),
                ],
              ),
            )
          else ...<Widget>[
            const CilsInstructionCard(
              icon: Icons.chat_rounded,
              eyebrow: 'PROVA 2 · 3 MESSAGGI',
              title: 'Rispondi a 3 messaggi',
              body:
                  'Leggi ogni messaggio e scrivi una risposta. Scrivi da 15 a 30 parole per ogni risposta.',
            ),
            SizedBox(height: 12.h),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Messaggio ${m + 1} di 3',
                    style: PlText.body(
                      size: 11,
                      weight: FontWeight.w700,
                      color: PlColors.darkGreen,
                    ),
                  ),
                ),
                _steps(c),
              ],
            ),
            SizedBox(height: 10.h),
            PlCard(
              radius: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'MESSAGGIO RICEVUTO',
                          style: PlText.label(
                            color: PlColors.mutedText,
                            size: 8.5,
                          ),
                        ),
                      ),
                      CefrToneChip(msg.from, size: 8, bordered: true),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    msg.text,
                    style: PlText.body(size: 12.5, weight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: 12.h),
          _AnswerBox(
            label: 'LA TUA RISPOSTA',
            saved: 'BOZZA SALVATA',
            initial: c.replies[m],
            focusNode: focus,
            onChanged: c.setReply,
            counter: (String t) => '${c.wordCount(t)} / 15–30 parole',
            trailing: nav,
          ),
        ],
      );
    });
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton(this.label, this.onTap);

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
        decoration: plChunky(radius: 20, depth: 2),
        child: Text(
          label,
          style: PlText.body(
            size: 10,
            weight: FontWeight.w700,
            color: onTap == null ? PlColors.faintText : PlColors.text,
          ),
        ),
      ),
    );
  }
}

/// Tap-to-talk card with the mic button and a static waveform.
class _MicCard extends StatelessWidget {
  const _MicCard({required this.title, required this.note, this.progress});

  final String title;
  final String note;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: plChunky(
        border: PlColors.darkGreen,
        shadow: PlColors.limeShadow,
        radius: 18,
      ),
      child: Column(
        children: <Widget>[
          Text(title, style: PlText.body(size: 12, weight: FontWeight.w800)),
          SizedBox(height: 10.h),
          Container(
            width: 44.w,
            height: 44.w,
            decoration: plChunky(
              fill: PlColors.darkGreen,
              border: PlColors.darkGreenShadow,
              shadow: PlColors.darkGreenShadow,
              radius: 30,
              depth: 3,
            ),
            child: Icon(Icons.mic_rounded, size: 22.sp, color: Colors.white),
          ),
          SizedBox(height: 6.h),
          SizedBox(
            width: 60.w,
            child: PlWaveform(
              progress: 1,
              bars: 9,
              height: 16,
              active: PlColors.darkGreen,
            ),
          ),
          if (progress != null) ...<Widget>[
            SizedBox(height: 8.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(4.r),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5.h,
                backgroundColor: PlColors.track,
                color: PlColors.orange,
              ),
            ),
            SizedBox(height: 4.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('00:48', style: PlText.caption(size: 9)),
                Text('circa 1:30', style: PlText.caption(size: 9)),
              ],
            ),
          ],
          SizedBox(height: 6.h),
          Text(
            note,
            textAlign: TextAlign.center,
            style: PlText.caption(size: 10),
          ),
        ],
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.letter,
    required this.title,
    required this.text,
    required this.selected,
    required this.onTap,
    this.big = false,
  });

  final String letter;
  final String title;
  final String text;
  final bool selected;
  final VoidCallback onTap;
  final bool big;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: CefrSelectTile(
        selected: selected,
        onTap: onTap,
        radius: 16,
        padding: EdgeInsets.all(10.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CilsLetter(letter, selected: selected),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          title,
                          style: big
                              ? PlText.body(size: 12, weight: FontWeight.w800)
                              : PlText.label(
                                  color: PlColors.mutedText,
                                  size: 8.5,
                                ),
                        ),
                      ),
                      if (selected) const PlTag('SCELTO'),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Text(text, style: PlText.body(size: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Orale · Prova 1 — choose a situation, then talk with the AI examiner.
class CilsOralDialogue extends StatelessWidget {
  const CilsOralDialogue({super.key});

  @override
  Widget build(BuildContext context) {
    final CilsExamController c = cilsCtrl();
    return Obx(() {
      final int chosen = c.situation.value;
      if (!c.dialogStarted.value) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const CilsInstructionCard(
              icon: Icons.record_voice_over_rounded,
              title: 'Parla con l’esaminatore',
              body:
                  'Scegli 1 situazione su 2. L’esaminatore AI fa l’impiegato. Ascolta le sue '
                  'domande e rispondi a voce. Il dialogo dura 2–3 minuti.',
            ),
            SizedBox(height: 12.h),
            Text(
              'Scegli 1 situazione per iniziare',
              style: PlText.body(size: 12, weight: FontWeight.w800),
            ),
            SizedBox(height: 8.h),
            for (int i = 0; i < CilsDummyData.oralSituations.length; i++)
              _ChoiceCard(
                letter: i == 0 ? 'A' : 'B',
                title: CilsDummyData.oralSituations[i].title,
                text: CilsDummyData.oralSituations[i].text,
                selected: chosen == i,
                onTap: () => c.situation.value = i,
              ),
          ],
        );
      }
      final CilsChoice s = CilsDummyData.oralSituations[chosen];
      return Column(
        children: <Widget>[
          Container(
            padding: EdgeInsets.all(9.w),
            decoration: plChunky(
              fill: PlColors.paleGreen,
              border: PlColors.darkGreen,
              shadow: PlColors.limeShadow,
              radius: 14,
              depth: 2,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                CilsLetter(chosen == 0 ? 'A' : 'B', selected: true),
                SizedBox(width: 7.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'SITUAZIONE ATTIVA',
                        style: PlText.label(color: PlColors.darkGreen, size: 8),
                      ),
                      Text(
                        s.text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: PlText.body(size: 10),
                      ),
                    ],
                  ),
                ),
                const PlTag('SCELTA'),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          for (final (bool, String) line in CilsDummyData.oralChats[chosen])
            _Bubble(ai: line.$1, text: line.$2),
          SizedBox(height: 14.h),
          const _MicCard(
            title: 'Tocca a te: rispondi all’impiegato',
            note:
                'Ti sto ascoltando… L’impiegato risponde quando smetti di parlare.\nUna sola registrazione, come nell’esame vero.',
          ),
        ],
      );
    });
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.ai, required this.text});

  final bool ai;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        mainAxisAlignment: ai ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (ai) ...<Widget>[
            Container(
              width: 22.w,
              height: 22.w,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: PlColors.darkGreen,
              ),
              child: Text(
                'AI',
                style: PlText.label(color: Colors.white, size: 8),
              ),
            ),
            SizedBox(width: 6.w),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(maxWidth: 240.w),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: ai ? Colors.white : PlColors.paleGreen,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: ai ? PlColors.border : PlColors.paleGreenBorder,
                ),
              ),
              child: Text(text, style: PlText.body(size: 11)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Orale · Prova 2 — monologue on one of two topics.
class CilsOralMonologue extends StatelessWidget {
  const CilsOralMonologue({super.key});

  @override
  Widget build(BuildContext context) {
    final CilsExamController c = cilsCtrl();
    return Obx(() {
      final int chosen = c.topic.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const CilsInstructionCard(
            icon: Icons.campaign_rounded,
            title: 'Parla da solo di un argomento',
            body:
                'Scegli 1 argomento su 2. Poi parla per circa 1 minuto e mezzo. L’esaminatore '
                'AI ti ascolta. Se ti fermi, ti fa una domanda per aiutarti.',
          ),
          SizedBox(height: 12.h),
          Text(
            'Scegli 1 argomento',
            style: PlText.body(size: 12, weight: FontWeight.w800),
          ),
          SizedBox(height: 8.h),
          for (int i = 0; i < CilsDummyData.oralTopics.length; i++)
            _ChoiceCard(
              letter: i == 0 ? 'A' : 'B',
              title: CilsDummyData.oralTopics[i].title,
              text: CilsDummyData.oralTopics[i].text,
              selected: chosen == i,
              big: true,
              onTap: () => c.topic.value = i,
            ),
          if (chosen >= 0) ...<Widget>[
            SizedBox(height: 4.h),
            const _MicCard(
              title: 'Parla ora',
              progress: 0.53,
              note:
                  'Ti sto ascoltando… Una sola registrazione, come nell’esame vero.',
            ),
          ],
        ],
      );
    });
  }
}
