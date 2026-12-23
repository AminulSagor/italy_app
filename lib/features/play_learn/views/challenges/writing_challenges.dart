import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/play_learn_models.dart';
import '../../play_learn_style.dart';
import '../widgets/pl_common.dart';
import 'listening_challenges.dart' show plNormalize, plWordCount;
import 'pl_challenge_base.dart';

// ---------------------------------------------------------------------------
// Free write (quick reply / free recall)
// ---------------------------------------------------------------------------

class PlFreeWriteBody extends PlChallengeBody<PlFreeWriteChallenge> {
  const PlFreeWriteBody({
    super.key,
    required super.challenge,
    required super.locked,
    required super.onAnswer,
  });

  @override
  State<PlFreeWriteBody> createState() => _PlFreeWriteBodyState();
}

class _PlFreeWriteBodyState extends State<PlFreeWriteBody> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _changed() {
    setState(() {});
    final int words = plWordCount(_text.text);
    widget.onAnswer(
      complete: words > 0,
      correct: words >= widget.challenge.minWords,
    );
  }

  void _insert(String phrase) {
    final String base = _text.text.trimRight();
    _text.text = base.isEmpty ? phrase : '$base $phrase';
    _text.selection = TextSelection.collapsed(offset: _text.text.length);
    _changed();
  }

  @override
  Widget build(BuildContext context) {
    final PlFreeWriteChallenge c = widget.challenge;
    final int words = plWordCount(_text.text);
    final bool enough = words >= c.minWords;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            PlTag(
              c.tag,
              icon: c.sender != null
                  ? Icons.chat_bubble_rounded
                  : Icons.psychology_rounded,
            ),
            const Spacer(),
            PlPill(c.levelLabel),
          ],
        ),
        SizedBox(height: 10.h),
        PlHeading(c.title, size: 19),
        SizedBox(height: 12.h),
        if (c.sender != null) _chatBubble(c) else _taskCard(c),
        SizedBox(height: 14.h),
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.fromLTRB(14.w, 4.h, 14.w, 10.h),
          decoration: widget.locked
              ? (enough ? PlTone.correct : PlTone.incorrect).decoration(
                  radius: 24,
                )
              : plChunky(radius: 24, depth: 4),
          child: Column(
            children: <Widget>[
              TextField(
                controller: _text,
                enabled: !widget.locked,
                minLines: 4,
                maxLines: 6,
                onChanged: (_) => _changed(),
                style: PlText.body(size: 13.5, weight: FontWeight.w600),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: c.sender != null
                      ? 'Write your reply in Italian…'
                      : c.hint,
                  hintStyle: PlText.body(size: 13, color: PlColors.faintText),
                ),
              ),
              Divider(height: 8.h, color: PlColors.track),
              Row(
                children: <Widget>[
                  if (c.sender != null)
                    Text(
                      'TARGET · ${c.minWords}–${c.maxWords} WORDS',
                      style: PlText.label(size: 8.5),
                    )
                  else
                    GestureDetector(
                      onTap: widget.locked
                          ? null
                          : () => _insert('Scusa, Luca!'),
                      child: Text(
                        'Need a starter?',
                        style: PlText.label(color: PlColors.darkGreen, size: 9),
                      ),
                    ),
                  const Spacer(),
                  PlPill(
                    '$words / ${c.maxWords} words',
                    fill: enough ? PlColors.lime : PlColors.limeSoft,
                    border: enough ? PlColors.lime : PlColors.limeSoft,
                  ),
                ],
              ),
            ],
          ),
        ),
        if (c.phrases.isNotEmpty && !widget.locked) ...<Widget>[
          SizedBox(height: 14.h),
          const PlSectionLabel('TAP TO INSERT A PHRASE'),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: c.phrases
                .map(
                  (String p) => PlChip(
                    p,
                    dense: true,
                    leading: Icons.add_rounded,
                    tone: PlTone.selected,
                    onTap: () => _insert(p),
                  ),
                )
                .toList(),
          ),
        ],
      ],
    );
  }

  Widget _chatBubble(PlFreeWriteChallenge c) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Container(
          width: 30.w,
          height: 30.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: PlColors.peach,
            border: Border.all(color: PlColors.peachBorder),
          ),
          child: Icon(Icons.face_rounded, size: 18.sp, color: PlColors.brown),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: PlCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  c.sender!,
                  style: PlText.label(color: PlColors.darkGreen, size: 10),
                ),
                SizedBox(height: 4.h),
                Text(
                  c.prompt,
                  style: PlText.body(size: 13.5, weight: FontWeight.w600),
                ),
                SizedBox(height: 6.h),
                Text(c.hint, style: PlText.caption(size: 10)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _taskCard(PlFreeWriteChallenge c) {
    return PlCard(
      fill: PlColors.peach,
      border: PlColors.peachBorder,
      shadow: PlColors.peachBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            c.prompt,
            style: PlText.body(
              size: 13,
              weight: FontWeight.w700,
              color: PlColors.brown,
            ),
          ),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 6.w,
            children: c.checklist
                .map(
                  (String item) => PlPill(
                    item,
                    icon: Icons.check_circle_outline_rounded,
                    border: PlColors.peachBorder,
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Word build (dictation / sentence reconstruction)
// ---------------------------------------------------------------------------

class PlWordBuildBody extends PlChallengeBody<PlWordBuildChallenge> {
  const PlWordBuildBody({
    super.key,
    required super.challenge,
    required super.locked,
    required super.onAnswer,
  });

  @override
  State<PlWordBuildBody> createState() => _PlWordBuildBodyState();
}

class _PlWordBuildBodyState extends State<PlWordBuildBody>
    with PlFakePlayback<PlWordBuildBody> {
  /// Indices into tiles, in the order the learner placed them.
  final List<int> _placed = <int>[];
  bool _hint = false;

  void _report() {
    final List<String> words = _placed
        .map((int i) => widget.challenge.tiles[i])
        .toList();
    final List<String> want = widget.challenge.answer;
    bool correct = words.length == want.length;
    for (int i = 0; correct && i < want.length; i++) {
      if (words[i] != want[i]) correct = false;
    }
    widget.onAnswer(complete: _placed.isNotEmpty, correct: correct);
  }

  @override
  Widget build(BuildContext context) {
    final PlWordBuildChallenge c = widget.challenge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            PlTag(
              c.tag,
              icon: c.fromAudio
                  ? Icons.hearing_rounded
                  : Icons.view_week_rounded,
            ),
            const Spacer(),
            const PlPill('A2'),
          ],
        ),
        SizedBox(height: 10.h),
        PlHeading(c.title, size: 19),
        SizedBox(height: 12.h),
        if (c.fromAudio) _voiceNote(c) else _promptCard(c),
        SizedBox(height: 14.h),
        _answerArea(c),
        SizedBox(height: 14.h),
        PlSectionLabel(
          c.fromAudio ? 'WORD BANK' : 'TAP TILES IN ORDER',
          trailing: c.fromAudio
              ? PlPill(
                  '${_placed.length} placed',
                  fill: PlColors.lime,
                  border: PlColors.lime,
                )
              : null,
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: <Widget>[
            for (int i = 0; i < c.tiles.length; i++)
              if (!_placed.contains(i))
                PlChip(
                  c.tiles[i],
                  dense: true,
                  onTap: widget.locked
                      ? null
                      : () {
                          setState(() => _placed.add(i));
                          _report();
                        },
                ),
          ],
        ),
      ],
    );
  }

  Widget _voiceNote(PlWordBuildChallenge c) {
    return PlCard(
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              PlPressable(
                onTap: togglePlayback,
                child: Container(
                  width: 44.w,
                  height: 44.w,
                  decoration: plChunky(
                    fill: PlColors.lime,
                    border: PlColors.darkGreen,
                    shadow: PlColors.darkGreen,
                    radius: 14,
                  ),
                  child: Icon(
                    playing ? Icons.pause_rounded : Icons.volume_up_rounded,
                    color: PlColors.darkGreen,
                    size: 22.sp,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            c.prompt,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PlText.body(
                              size: 11,
                              weight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text('0:04', style: PlText.label(size: 9)),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    PlWaveform(
                      progress: playback,
                      bars: 14,
                      height: 18,
                      active: PlColors.darkGreen,
                      inactive: PlColors.paleGreenBorder,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              const PlPill(
                '0.75×',
                icon: Icons.speed_rounded,
                fill: PlColors.peach,
                border: PlColors.peachBorder,
                color: PlColors.brown,
              ),
            ],
          ),
          Divider(height: 18.h, color: PlColors.track),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Listen carefully & tap the words',
                  style: PlText.caption(size: 10),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _hint = !_hint),
                child: Text(
                  _hint ? c.answer.first : 'Show hint',
                  style: PlText.label(color: PlColors.darkGreen, size: 9),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _promptCard(PlWordBuildChallenge c) {
    return PlCard(
      child: Row(
        children: <Widget>[
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: PlColors.peach,
              border: Border.all(color: PlColors.peachBorder, width: 1.4),
            ),
            child: Icon(
              Icons.translate_rounded,
              size: 18.sp,
              color: PlColors.brown,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              c.prompt,
              style: PlText.body(size: 14, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _answerArea(PlWordBuildChallenge c) {
    final List<String> want = c.answer;
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: 92.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: PlColors.chip,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: PlColors.border, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                c.fromAudio ? 'YOUR ANSWER' : 'YOUR SENTENCE',
                style: PlText.label(size: 9),
              ),
              const Spacer(),
              if (!widget.locked)
                GestureDetector(
                  onTap: () {
                    setState(_placed.clear);
                    _report();
                  },
                  child: Text(
                    'Clear all',
                    style: PlText.label(
                      color: c.fromAudio ? PlColors.red : PlColors.darkGreen,
                      size: 9,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: <Widget>[
              for (int pos = 0; pos < _placed.length; pos++)
                PlChip(
                  c.tiles[_placed[pos]],
                  dense: true,
                  tone: widget.locked
                      ? (pos < want.length && c.tiles[_placed[pos]] == want[pos]
                            ? PlTone.correct
                            : PlTone.incorrect)
                      : PlTone.selected,
                  onTap: widget.locked
                      ? null
                      : () {
                          setState(() => _placed.removeAt(pos));
                          _report();
                        },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Error spotting
// ---------------------------------------------------------------------------

class PlErrorSpotBody extends PlChallengeBody<PlErrorSpotChallenge> {
  const PlErrorSpotBody({
    super.key,
    required super.challenge,
    required super.locked,
    required super.onAnswer,
  });

  @override
  State<PlErrorSpotBody> createState() => _PlErrorSpotBodyState();
}

class _PlErrorSpotBodyState extends State<PlErrorSpotBody> {
  final TextEditingController _fix = TextEditingController();
  int? _picked;

  @override
  void dispose() {
    _fix.dispose();
    super.dispose();
  }

  void _report() {
    final PlErrorSpotChallenge c = widget.challenge;
    widget.onAnswer(
      complete: _picked != null && _fix.text.trim().isNotEmpty,
      correct:
          _picked == c.wrongIndex &&
          plNormalize(_fix.text) == plNormalize(c.correction),
    );
  }

  @override
  Widget build(BuildContext context) {
    final PlErrorSpotChallenge c = widget.challenge;
    final bool fixedRight = plNormalize(_fix.text) == plNormalize(c.correction);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            PlTag(c.tag, icon: Icons.search_rounded),
            const Spacer(),
            const PlPill('A2'),
          ],
        ),
        SizedBox(height: 10.h),
        PlHeading('Tap the mistake and fix it', subtitle: c.meaning, size: 19),
        SizedBox(height: 12.h),
        PlCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text('TAP ONE WORD TO EDIT', style: PlText.label(size: 9)),
                  const Spacer(),
                  Icon(
                    Icons.edit_rounded,
                    size: 14.sp,
                    color: PlColors.darkGreen,
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Wrap(
                spacing: 6.w,
                runSpacing: 8.h,
                children: <Widget>[
                  for (int i = 0; i < c.words.length; i++)
                    PlChip(
                      i == _picked && widget.locked && fixedRight
                          ? _fix.text.trim()
                          : c.words[i],
                      dense: true,
                      tone: _tone(i),
                      onTap: widget.locked
                          ? null
                          : () {
                              setState(() => _picked = i);
                              _report();
                            },
                    ),
                ],
              ),
            ],
          ),
        ),
        if (_picked != null) ...<Widget>[
          SizedBox(height: 14.h),
          PlCard(
            fill: PlColors.peach,
            border: PlColors.peachBorder,
            shadow: PlColors.peachBorder,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      'REPLACE “${c.words[_picked!].toUpperCase()}” WITH:',
                      style: PlText.label(color: PlColors.brown, size: 9),
                    ),
                    const Spacer(),
                    Text(
                      'Gender agreement',
                      style: PlText.label(color: PlColors.brown, size: 8.5),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  decoration: plChunky(
                    radius: 24,
                    depth: 2,
                    border: PlColors.peachBorder,
                  ),
                  child: TextField(
                    controller: _fix,
                    enabled: !widget.locked,
                    onChanged: (_) {
                      setState(() {});
                      _report();
                    },
                    style: PlText.body(size: 13, weight: FontWeight.w700),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Type the correct word…',
                      hintStyle: PlText.body(
                        size: 13,
                        color: PlColors.faintText,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Wrap(
                  spacing: 6.w,
                  children: c.suggestions
                      .map(
                        (String s) => PlChip(
                          s,
                          dense: true,
                          tone: plNormalize(_fix.text) == s
                              ? PlTone.selected
                              : PlTone.neutral,
                          onTap: widget.locked
                              ? null
                              : () {
                                  _fix.text = s;
                                  setState(() {});
                                  _report();
                                },
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  PlTone _tone(int i) {
    if (i != _picked) return PlTone.neutral;
    if (!widget.locked) return PlTone.incorrect;
    final bool ok =
        _picked == widget.challenge.wrongIndex &&
        plNormalize(_fix.text) == plNormalize(widget.challenge.correction);
    return ok ? PlTone.correct : PlTone.incorrect;
  }
}

// ---------------------------------------------------------------------------
// Rapid recall: translate before the timer runs out
// ---------------------------------------------------------------------------

class PlRapidRecallBody extends PlChallengeBody<PlRapidRecallChallenge> {
  const PlRapidRecallBody({
    super.key,
    required super.challenge,
    required super.locked,
    required super.onAnswer,
  });

  @override
  State<PlRapidRecallBody> createState() => _PlRapidRecallBodyState();
}

class _PlRapidRecallBodyState extends State<PlRapidRecallBody> {
  static const int _seconds = 15;
  final TextEditingController _text = TextEditingController();
  Timer? _timer;
  int _left = _seconds;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted || widget.locked) return;
      if (_left <= 0) {
        t.cancel();
        return;
      }
      setState(() => _left--);
      if (_left == 0) widget.onAnswer(complete: true, correct: _isCorrect);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _text.dispose();
    super.dispose();
  }

  bool get _isCorrect => widget.challenge.accepted.any(
    (String a) => plNormalize(a) == plNormalize(_text.text),
  );

  void _changed() {
    setState(() {});
    widget.onAnswer(
      complete: _text.text.trim().isNotEmpty || _left == 0,
      correct: _isCorrect,
    );
  }

  @override
  Widget build(BuildContext context) {
    final PlRapidRecallChallenge c = widget.challenge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            PlTag(c.tag, icon: Icons.bolt_rounded),
            const Spacer(),
            PlPill(
              '${_left}s',
              icon: Icons.timer_rounded,
              fill: PlColors.peach,
              border: PlColors.peachBorder,
              color: PlColors.brown,
            ),
          ],
        ),
        SizedBox(height: 10.h),
        const PlHeading('Translate before time’s up', size: 19),
        SizedBox(height: 12.h),
        PlCard(
          fill: PlColors.darkGreen,
          border: PlColors.darkGreenShadow,
          shadow: PlColors.darkGreenShadow,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    c.context,
                    style: PlText.label(color: PlColors.lime, size: 9),
                  ),
                  const Spacer(),
                  Icon(Icons.bolt_rounded, size: 14.sp, color: PlColors.lime),
                ],
              ),
              SizedBox(height: 6.h),
              Text(
                c.english,
                style: PlText.title(color: Colors.white, size: 19),
              ),
              SizedBox(height: 10.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: LinearProgressIndicator(
                  minHeight: 6.h,
                  value: _left / _seconds,
                  color: PlColors.lime,
                  backgroundColor: PlColors.darkGreenShadow,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.fromLTRB(14.w, 2.h, 14.w, 10.h),
          decoration: widget.locked
              ? (_isCorrect ? PlTone.correct : PlTone.incorrect).decoration(
                  radius: 24,
                )
              : plChunky(radius: 24, depth: 4),
          child: Column(
            children: <Widget>[
              TextField(
                controller: _text,
                enabled: !widget.locked && _left > 0,
                onChanged: (_) => _changed(),
                style: PlText.body(size: 14, weight: FontWeight.w700),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Type fast in Italian…',
                  hintStyle: PlText.body(size: 13, color: PlColors.faintText),
                ),
              ),
              Row(
                children: <Widget>[
                  Text('SPEED BONUS · +5 XP', style: PlText.label(size: 8.5)),
                  const Spacer(),
                  Text(
                    '3–4 words',
                    style: PlText.label(color: PlColors.darkGreen, size: 8.5),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (!widget.locked) ...<Widget>[
          SizedBox(height: 14.h),
          const PlSectionLabel('QUICK TAP HELPERS'),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            children: c.helpers
                .map(
                  (String h) => PlChip(
                    h,
                    dense: true,
                    tone: PlTone.selected,
                    onTap: () {
                      final String base = _text.text.trimRight();
                      _text.text = base.isEmpty ? h : '$base $h';
                      _text.selection = TextSelection.collapsed(
                        offset: _text.text.length,
                      );
                      _changed();
                    },
                  ),
                )
                .toList(),
          ),
        ],
      ],
    );
  }
}
