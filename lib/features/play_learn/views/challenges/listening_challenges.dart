import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/play_learn_models.dart';
import '../../play_learn_style.dart';
import '../widgets/pl_common.dart';
import 'pl_challenge_base.dart';

const List<String> _letters = <String>['A', 'B', 'C', 'D', 'E'];

PlTone plChoiceTone({
  required int index,
  required int? selected,
  required int correct,
  required bool locked,
}) {
  if (!locked) return index == selected ? PlTone.selected : PlTone.neutral;
  if (index == correct) return PlTone.correct;
  if (index == selected) return PlTone.incorrect;
  return PlTone.muted;
}

// ---------------------------------------------------------------------------
// Audio multiple choice (Al Bar runner + Speed Control)
// ---------------------------------------------------------------------------

class PlAudioMcqBody extends PlChallengeBody<PlAudioMcqChallenge> {
  const PlAudioMcqBody({
    super.key,
    required super.challenge,
    required super.locked,
    required super.onAnswer,
  });

  @override
  State<PlAudioMcqBody> createState() => _PlAudioMcqBodyState();
}

class _PlAudioMcqBodyState extends State<PlAudioMcqBody> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final PlAudioMcqChallenge c = widget.challenge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PlAudioCard(
          tag: c.tag,
          duration: c.duration,
          speedToggle: c.withSpeedToggle,
        ),
        SizedBox(height: 18.h),
        PlHeading(c.question, subtitle: c.questionGloss, size: 19),
        SizedBox(height: 14.h),
        for (int i = 0; i < c.options.length; i++) ...<Widget>[
          PlOptionTile(
            text: c.options[i].text,
            badge: _letters[i],
            tone: plChoiceTone(
              index: i,
              selected: _selected,
              correct: c.correctIndex,
              locked: widget.locked,
            ),
            onTap: widget.locked
                ? null
                : () {
                    setState(() => _selected = i);
                    widget.onAnswer(
                      complete: true,
                      correct: i == c.correctIndex,
                    );
                  },
          ),
          SizedBox(height: 10.h),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Sentence match: tap a clip, then the sentence it says
// ---------------------------------------------------------------------------

class PlSentenceMatchBody extends PlChallengeBody<PlSentenceMatchChallenge> {
  const PlSentenceMatchBody({
    super.key,
    required super.challenge,
    required super.locked,
    required super.onAnswer,
  });

  @override
  State<PlSentenceMatchBody> createState() => _PlSentenceMatchBodyState();
}

class _PlSentenceMatchBodyState extends State<PlSentenceMatchBody> {
  int _playing = 1;
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final PlSentenceMatchChallenge c = widget.challenge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const PlHeading(
          'Match the spoken sentence',
          subtitle: 'Listen to a clip, then tap the matching Italian sentence.',
        ),
        SizedBox(height: 16.h),
        for (int i = 0; i < c.sentences.length; i++) ...<Widget>[
          Row(
            children: <Widget>[
              PlPressable(
                onTap: () => setState(() => _playing = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 82.w,
                  height: 62.h,
                  decoration: (i == _playing ? PlTone.selected : PlTone.neutral)
                      .decoration(radius: 30)
                      .copyWith(
                        color: i == _playing
                            ? PlColors.darkGreen
                            : Colors.white,
                      ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        i == _playing
                            ? Icons.volume_up_rounded
                            : Icons.play_arrow_rounded,
                        size: 16.sp,
                        color: i == _playing ? PlColors.lime : PlColors.text,
                      ),
                      Text(
                        'Clip ${i + 1}',
                        style: PlText.label(
                          color: i == _playing ? PlColors.lime : PlColors.text,
                          size: 9,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: PlOptionTile(
                  text: c.sentences[i],
                  radius: 16,
                  tone: plChoiceTone(
                    index: i,
                    selected: _selected,
                    correct: c.correctIndex,
                    locked: widget.locked,
                  ),
                  trailing: const SizedBox.shrink(),
                  onTap: widget.locked
                      ? null
                      : () {
                          setState(() => _selected = i);
                          widget.onAnswer(
                            complete: true,
                            correct: i == c.correctIndex,
                          );
                        },
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Fill in the blank from audio
// ---------------------------------------------------------------------------

class PlListenFillBody extends PlChallengeBody<PlListenFillChallenge> {
  const PlListenFillBody({
    super.key,
    required super.challenge,
    required super.locked,
    required super.onAnswer,
  });

  @override
  State<PlListenFillBody> createState() => _PlListenFillBodyState();
}

class _PlListenFillBodyState extends State<PlListenFillBody> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final PlListenFillChallenge c = widget.challenge;
    final PlTone blankTone = _selected == null
        ? PlTone.neutral
        : plChoiceTone(
            index: _selected!,
            selected: _selected,
            correct: c.correctIndex,
            locked: widget.locked,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PlAudioCard(tag: c.tag, duration: '0:14'),
        SizedBox(height: 18.h),
        const PlHeading(
          'Complete what you hear',
          subtitle: 'Tap the missing word chip to fill the blank.',
        ),
        SizedBox(height: 14.h),
        PlCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'SENTENCE',
                style: PlText.label(color: PlColors.darkGreen, size: 9),
              ),
              SizedBox(height: 8.h),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6.w,
                runSpacing: 6.h,
                children: <Widget>[
                  Text(
                    c.before,
                    style: PlText.body(size: 15, weight: FontWeight.w600),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 4.h,
                    ),
                    decoration: blankTone.decoration(radius: 20, depth: 2),
                    child: Text(
                      _selected == null ? '_____' : c.chips[_selected!],
                      style: PlText.body(
                        size: 14,
                        weight: FontWeight.w800,
                        color: blankTone.text,
                      ),
                    ),
                  ),
                  Text(
                    c.after,
                    style: PlText.body(size: 15, weight: FontWeight.w600),
                  ),
                ],
              ),
              Divider(height: 18.h, color: PlColors.track),
              Text(c.gloss, style: PlText.caption(size: 10)),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        const PlSectionLabel('MISSING WORD CHIPS'),
        SizedBox(height: 8.h),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10.h,
          crossAxisSpacing: 10.w,
          childAspectRatio: 3.6,
          children: <Widget>[
            for (int i = 0; i < c.chips.length; i++)
              PlOptionTile(
                text: c.chips[i],
                tone: plChoiceTone(
                  index: i,
                  selected: _selected,
                  correct: c.correctIndex,
                  locked: widget.locked,
                ),
                onTap: widget.locked
                    ? null
                    : () {
                        setState(() => _selected = i);
                        widget.onAnswer(
                          complete: true,
                          correct: i == c.correctIndex,
                        );
                      },
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Sound → image
// ---------------------------------------------------------------------------

class PlSoundImageBody extends PlChallengeBody<PlSoundImageChallenge> {
  const PlSoundImageBody({
    super.key,
    required super.challenge,
    required super.locked,
    required super.onAnswer,
  });

  @override
  State<PlSoundImageBody> createState() => _PlSoundImageBodyState();
}

class _PlSoundImageBodyState extends State<PlSoundImageBody> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final PlSoundImageChallenge c = widget.challenge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PlAudioCard(
          tag: c.tag,
          duration: '0:09',
          showTranscript: false,
          hint: 'Tap to replay',
        ),
        SizedBox(height: 18.h),
        const PlHeading(
          'Pick the matching scene',
          subtitle: 'Tap the visual card that matches what you hear.',
        ),
        SizedBox(height: 14.h),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12.h,
          crossAxisSpacing: 12.w,
          childAspectRatio: 0.98,
          children: <Widget>[
            for (int i = 0; i < c.options.length; i++)
              _sceneCard(
                c.options[i],
                plChoiceTone(
                  index: i,
                  selected: _selected,
                  correct: c.correctIndex,
                  locked: widget.locked,
                ),
                widget.locked
                    ? null
                    : () {
                        setState(() => _selected = i);
                        widget.onAnswer(
                          complete: true,
                          correct: i == c.correctIndex,
                        );
                      },
              ),
          ],
        ),
      ],
    );
  }

  Widget _sceneCard(PlOption option, PlTone tone, VoidCallback? onTap) {
    final bool marked = tone == PlTone.selected || tone == PlTone.correct;
    return PlPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.all(8.w),
        decoration: tone.decoration(radius: 24),
        child: Stack(
          children: <Widget>[
            Column(
              children: <Widget>[
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: marked ? Colors.white : PlColors.chip,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Icon(
                      option.icon,
                      size: 40.sp,
                      color: PlColors.darkGreen,
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  option.text,
                  style: PlText.body(
                    size: 12,
                    weight: FontWeight.w800,
                    color: tone.text,
                  ),
                ),
                if (option.subtitle != null)
                  Text(option.subtitle!, style: PlText.caption(size: 9)),
                SizedBox(height: 2.h),
              ],
            ),
            if (marked || tone == PlTone.incorrect)
              Positioned(
                right: 2.w,
                top: 2.w,
                child: PlStatusIcon(correct: tone != PlTone.incorrect),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Matching pairs (audio ↔ text, or idiom ↔ meaning)
// ---------------------------------------------------------------------------

class PlMatchPairsBody extends PlChallengeBody<PlMatchPairsChallenge> {
  const PlMatchPairsBody({
    super.key,
    required super.challenge,
    required super.locked,
    required super.onAnswer,
  });

  @override
  State<PlMatchPairsBody> createState() => _PlMatchPairsBodyState();
}

class _PlMatchPairsBodyState extends State<PlMatchPairsBody> {
  /// left index → right index chosen by the learner.
  final Map<int, int> _pairs = <int, int>{};
  int? _activeLeft;

  void _tapLeft(int i) {
    setState(() {
      _pairs.remove(i);
      _activeLeft = i;
    });
    _report();
  }

  void _tapRight(int r) {
    final int? left = _activeLeft;
    if (left == null) return;
    setState(() {
      _pairs.removeWhere((int _, int v) => v == r);
      _pairs[left] = r;
      _activeLeft = null;
      for (int i = 0; i < widget.challenge.left.length; i++) {
        if (!_pairs.containsKey(i)) {
          _activeLeft = i;
          break;
        }
      }
    });
    _report();
  }

  void _report() {
    final PlMatchPairsChallenge c = widget.challenge;
    final bool complete = _pairs.length == c.left.length;
    bool correct = complete;
    for (final MapEntry<int, int> e in _pairs.entries) {
      if (c.answer[e.key] != e.value) correct = false;
    }
    widget.onAnswer(complete: complete, correct: correct);
  }

  PlTone _leftTone(int i) {
    final int? r = _pairs[i];
    if (widget.locked && r != null) {
      return widget.challenge.answer[i] == r
          ? PlTone.correct
          : PlTone.incorrect;
    }
    if (i == _activeLeft) return PlTone.selected;
    return r != null ? PlTone.correct : PlTone.neutral;
  }

  PlTone _rightTone(int r) {
    final int? left = _pairs.entries
        .where((MapEntry<int, int> e) => e.value == r)
        .map((MapEntry<int, int> e) => e.key)
        .firstOrNull;
    if (left == null) return widget.locked ? PlTone.muted : PlTone.neutral;
    if (widget.locked) {
      return widget.challenge.answer[left] == r
          ? PlTone.correct
          : PlTone.incorrect;
    }
    return PlTone.selected;
  }

  @override
  void initState() {
    super.initState();
    _activeLeft = 0;
  }

  @override
  Widget build(BuildContext context) {
    final PlMatchPairsChallenge c = widget.challenge;
    final bool anyWrong =
        widget.locked &&
        _pairs.entries.any(
          (MapEntry<int, int> e) => c.answer[e.key] != e.value,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: PlTag(
                  c.tag,
                  icon: c.audioLeft
                      ? Icons.headphones_rounded
                      : Icons.link_rounded,
                ),
              ),
            ),
            const Spacer(),
            if (anyWrong)
              const PlPill(
                'MISMATCH',
                border: PlColors.redBorder,
                color: PlColors.red,
                fill: PlColors.redSoft,
              )
            else
              PlPill(
                '${_pairs.length} / ${c.left.length} ${c.audioLeft ? 'PAIRED' : 'MATCHED'}',
              ),
          ],
        ),
        SizedBox(height: 10.h),
        PlHeading(c.title, subtitle: c.subtitle, size: 19),
        SizedBox(height: 14.h),
        Row(
          children: <Widget>[
            Expanded(
              child: Center(
                child: Text(c.leftHeader, style: PlText.label(size: 9)),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Center(
                child: Text(c.rightHeader, style: PlText.label(size: 9)),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < c.left.length; i++)
                    Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: c.audioLeft
                          ? _audioCell(i, c.left[i], _leftTone(i))
                          : _textCell(
                              c.left[i],
                              _leftTone(i),
                              widget.locked ? null : () => _tapLeft(i),
                            ),
                    ),
                ],
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                children: <Widget>[
                  for (int r = 0; r < c.right.length; r++)
                    Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: _textCell(
                        c.right[r],
                        _rightTone(r),
                        widget.locked ? null : () => _tapRight(r),
                        center: true,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _textCell(
    String text,
    PlTone tone,
    VoidCallback? onTap, {
    bool center = false,
  }) {
    return PlPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 54.h,
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        alignment: center ? Alignment.center : Alignment.centerLeft,
        decoration: tone
            .decoration(radius: 26)
            .copyWith(
              color: tone == PlTone.selected && !center
                  ? PlColors.darkGreen
                  : null,
            ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                text,
                textAlign: center ? TextAlign.center : TextAlign.start,
                style: PlText.body(
                  size: 11.5,
                  weight: FontWeight.w700,
                  color: tone == PlTone.selected && !center
                      ? Colors.white
                      : tone.text,
                ),
              ),
            ),
            if (tone == PlTone.correct || tone == PlTone.incorrect)
              PlStatusIcon(correct: tone == PlTone.correct, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _audioCell(int i, String duration, PlTone tone) {
    final bool active = tone == PlTone.selected;
    return PlPressable(
      onTap: widget.locked ? null : () => _tapLeft(i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 54.h,
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        decoration: tone
            .decoration(radius: 26)
            .copyWith(
              color: active
                  ? PlColors.darkGreen
                  : (tone == PlTone.neutral ? Colors.white : null),
            ),
        child: Row(
          children: <Widget>[
            Container(
              width: 30.w,
              height: 30.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? PlColors.lime : PlColors.limeSoft,
              ),
              child: Icon(
                Icons.volume_up_rounded,
                size: 15.sp,
                color: PlColors.darkGreen,
              ),
            ),
            SizedBox(width: 8.w),
            PlWaveform(
              progress: active ? 1 : 0.4,
              bars: 5,
              height: 18,
              active: active ? PlColors.lime : PlColors.darkGreen,
              inactive: PlColors.paleGreenBorder,
            ),
            const Spacer(),
            if (tone == PlTone.correct || tone == PlTone.incorrect)
              PlStatusIcon(correct: tone == PlTone.correct, size: 16)
            else
              Text(
                duration,
                style: PlText.label(
                  color: active ? PlColors.lime : PlColors.mutedText,
                  size: 9,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Transcription
// ---------------------------------------------------------------------------

class PlTranscriptionBody extends PlChallengeBody<PlTranscriptionChallenge> {
  const PlTranscriptionBody({
    super.key,
    required super.challenge,
    required super.locked,
    required super.onAnswer,
  });

  @override
  State<PlTranscriptionBody> createState() => _PlTranscriptionBodyState();
}

String plNormalize(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r'[^\p{L}\s]', unicode: true), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

int plWordCount(String s) =>
    s.trim().isEmpty ? 0 : s.trim().split(RegExp(r'\s+')).length;

class _PlTranscriptionBodyState extends State<PlTranscriptionBody> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _changed() {
    setState(() {});
    widget.onAnswer(
      complete: _text.text.trim().isNotEmpty,
      correct:
          plNormalize(_text.text) == plNormalize(widget.challenge.expected),
    );
  }

  void _insert(String ch) {
    final TextSelection sel = _text.selection;
    final int at = sel.isValid ? sel.start : _text.text.length;
    _text.value = TextEditingValue(
      text: _text.text.replaceRange(at, sel.isValid ? sel.end : at, ch),
      selection: TextSelection.collapsed(offset: at + ch.length),
    );
    _changed();
  }

  @override
  Widget build(BuildContext context) {
    final PlTranscriptionChallenge c = widget.challenge;
    final bool correct = plNormalize(_text.text) == plNormalize(c.expected);
    final int expectedWords = plWordCount(c.expected);
    final int offBy =
        (plWordCount(_text.text) - expectedWords).abs() +
        _mismatchedWords(_text.text, c.expected);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PlAudioCard(tag: c.tag, duration: '0:12', showTranscript: false),
        SizedBox(height: 18.h),
        const PlHeading(
          'Type what you hear',
          subtitle: 'Listen to the audio and transcribe the Italian sentence.',
        ),
        SizedBox(height: 14.h),
        if (widget.locked)
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: EdgeInsets.all(14.w),
            decoration: (correct ? PlTone.correct : PlTone.incorrect)
                .decoration(radius: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        _text.text,
                        style: PlText.body(
                          size: 14,
                          weight: FontWeight.w800,
                          color: correct ? PlColors.deepText : PlColors.red,
                        ),
                      ),
                    ),
                    PlStatusIcon(correct: correct),
                  ],
                ),
                Divider(
                  height: 16.h,
                  color: correct
                      ? PlColors.paleGreenBorder
                      : PlColors.redBorder,
                ),
                Row(
                  children: <Widget>[
                    Text(
                      correct
                          ? 'EXACT MATCH · ITALIAN'
                          : 'YOUR RESPONSE · $offBy WORD${offBy == 1 ? '' : 'S'} OFF',
                      style: PlText.label(
                        size: 8.5,
                        color: correct ? PlColors.deepText : PlColors.red,
                      ),
                    ),
                    const Spacer(),
                    PlPill(
                      '$expectedWords words',
                      fill: correct ? PlColors.lime : Colors.white,
                    ),
                  ],
                ),
              ],
            ),
          )
        else
          PlCard(
            padding: EdgeInsets.fromLTRB(14.w, 6.h, 14.w, 12.h),
            child: Column(
              children: <Widget>[
                TextField(
                  controller: _text,
                  minLines: 4,
                  maxLines: 4,
                  onChanged: (_) => _changed(),
                  style: PlText.body(size: 14, weight: FontWeight.w600),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Type the Italian sentence…',
                    hintStyle: PlText.body(size: 14, color: PlColors.faintText),
                  ),
                ),
                Divider(height: 10.h, color: PlColors.track),
                Row(
                  children: <Widget>[
                    Text('DICTATION · ITALIAN', style: PlText.label(size: 8.5)),
                    const Spacer(),
                    PlPill(
                      '${plWordCount(_text.text)} words',
                      fill: PlColors.limeSoft,
                      border: PlColors.limeSoft,
                    ),
                  ],
                ),
              ],
            ),
          ),
        if (!widget.locked) ...<Widget>[
          SizedBox(height: 14.h),
          const PlSectionLabel('QUICK ACCENTS'),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 6.w,
            children: <String>['à', 'è', 'é', 'ì', 'ò', 'ù']
                .map(
                  (String ch) => PlPressable(
                    onTap: () => _insert(ch),
                    depth: 2,
                    child: Container(
                      width: 34.w,
                      height: 34.w,
                      alignment: Alignment.center,
                      decoration: plChunky(
                        fill: PlColors.limeSoft,
                        border: PlColors.darkGreen,
                        shadow: PlColors.darkGreen,
                        radius: 30,
                        depth: 2,
                      ),
                      child: Text(
                        ch,
                        style: PlText.body(size: 13, weight: FontWeight.w800),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ],
    );
  }

  int _mismatchedWords(String a, String b) {
    final List<String> wa = plNormalize(a).split(' ');
    final List<String> wb = plNormalize(b).split(' ');
    int diff = 0;
    for (int i = 0; i < wa.length && i < wb.length; i++) {
      if (wa[i] != wb[i]) diff++;
    }
    return diff;
  }
}
