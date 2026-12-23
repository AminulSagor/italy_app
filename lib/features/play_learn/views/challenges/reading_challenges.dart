import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/play_learn_models.dart';
import '../../play_learn_style.dart';
import '../widgets/pl_common.dart';
import 'listening_challenges.dart' show plChoiceTone;
import 'pl_challenge_base.dart';

const List<String> _letters = <String>['A', 'B', 'C', 'D', 'E'];

// ---------------------------------------------------------------------------
// Message + comprehension question (reading runner)
// ---------------------------------------------------------------------------

class PlReadingMcqBody extends PlChallengeBody<PlReadingMcqChallenge> {
  const PlReadingMcqBody({
    super.key,
    required super.challenge,
    required super.locked,
    required super.onAnswer,
  });

  @override
  State<PlReadingMcqBody> createState() => _PlReadingMcqBodyState();
}

class _PlReadingMcqBodyState extends State<PlReadingMcqBody> {
  int? _selected;
  bool _gloss = false;

  @override
  Widget build(BuildContext context) {
    final PlReadingMcqChallenge c = widget.challenge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PlCard(
          fill: PlColors.peach,
          border: PlColors.peachBorder,
          shadow: PlColors.peachBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: PlColors.brown,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.chrome_reader_mode_rounded,
                              size: 11.sp,
                              color: PlColors.peach,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              c.tag,
                              style: PlText.label(
                                color: PlColors.peach,
                                size: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  const Spacer(),
                  if (c.gloss != null)
                    GestureDetector(
                      onTap: () => setState(() => _gloss = !_gloss),
                      child: PlPill(
                        _gloss ? 'Italiano' : 'English gloss',
                        border: PlColors.peachBorder,
                        color: PlColors.brown,
                      ),
                    ),
                ],
              ),
              SizedBox(height: 10.h),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  _gloss ? c.gloss! : c.message,
                  key: ValueKey<bool>(_gloss),
                  style: PlText.body(
                    size: 13.5,
                    weight: FontWeight.w600,
                    color: PlColors.text,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 18.h),
        Text(c.question, style: PlText.title(size: 17)),
        SizedBox(height: 12.h),
        for (int i = 0; i < c.options.length; i++) ...<Widget>[
          PlOptionTile(
            text: c.options[i],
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
// Hotspot: tap the line in the note that answers the clue
// ---------------------------------------------------------------------------

class PlHotspotBody extends PlChallengeBody<PlHotspotChallenge> {
  const PlHotspotBody({
    super.key,
    required super.challenge,
    required super.locked,
    required super.onAnswer,
  });

  @override
  State<PlHotspotBody> createState() => _PlHotspotBodyState();
}

class _PlHotspotBodyState extends State<PlHotspotBody> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final PlHotspotChallenge c = widget.challenge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            PlTag(c.tag, icon: Icons.touch_app_rounded),
            const Spacer(),
            const PlPill('TAP IN NOTE'),
          ],
        ),
        SizedBox(height: 12.h),
        PlCard(
          fill: PlColors.limeSoft,
          border: PlColors.paleGreenBorder,
          shadow: PlColors.paleGreenBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'TARGET CLUE',
                style: PlText.label(color: PlColors.darkGreen, size: 9),
              ),
              SizedBox(height: 4.h),
              Text(
                c.clue,
                style: PlText.title(size: 18, color: PlColors.deepText),
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        PlCard(
          padding: EdgeInsets.all(10.w),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  SizedBox(width: 4.w),
                  Expanded(
                    child: Text(
                      c.noteTitle,
                      style: PlText.body(size: 12, weight: FontWeight.w800),
                    ),
                  ),
                  if (_selected != null)
                    PlPill(
                      'Zone ${_letters[_selected!]} selected',
                      fill: PlColors.lime,
                      border: PlColors.lime,
                    ),
                ],
              ),
              SizedBox(height: 10.h),
              for (int i = 0; i < c.lines.length; i++) ...<Widget>[
                _zone(i, c),
                SizedBox(height: 8.h),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _zone(int i, PlHotspotChallenge c) {
    final PlTone tone = plChoiceTone(
      index: i,
      selected: _selected,
      correct: c.correctIndex,
      locked: widget.locked,
    );
    final bool picked = tone != PlTone.neutral && tone != PlTone.muted;
    return PlPressable(
      onTap: widget.locked
          ? null
          : () {
              setState(() => _selected = i);
              widget.onAnswer(complete: true, correct: i == c.correctIndex);
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: picked
            ? tone.decoration(radius: 22)
            : BoxDecoration(
                color: PlColors.chip,
                borderRadius: BorderRadius.circular(22.r),
                border: Border.all(color: PlColors.border),
              ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                c.lines[i],
                style: PlText.body(
                  size: 12,
                  weight: picked ? FontWeight.w800 : FontWeight.w500,
                  color: picked ? tone.text : PlColors.text,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            PlBadge(_letters[i], tone: tone),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cloze / fill-the-blanks with a word bank (also used by Writing)
// ---------------------------------------------------------------------------

class PlClozeBody extends PlChallengeBody<PlClozeChallenge> {
  const PlClozeBody({
    super.key,
    required super.challenge,
    required super.locked,
    required super.onAnswer,
  });

  @override
  State<PlClozeBody> createState() => _PlClozeBodyState();
}

class _PlClozeBodyState extends State<PlClozeBody> {
  late final List<String?> _filled = List<String?>.filled(
    widget.challenge.answers.length,
    null,
  );
  int _active = 0;

  void _pick(String word) {
    setState(() {
      final int existing = _filled.indexOf(word);
      if (existing != -1) _filled[existing] = null;
      _filled[_active] = word;
      final int nextEmpty = _filled.indexOf(null);
      if (nextEmpty != -1) _active = nextEmpty;
    });
    final PlClozeChallenge c = widget.challenge;
    final bool complete = !_filled.contains(null);
    bool correct = complete;
    for (int i = 0; i < c.answers.length; i++) {
      if (_filled[i] != c.answers[i]) correct = false;
    }
    widget.onAnswer(complete: complete, correct: correct);
  }

  @override
  Widget build(BuildContext context) {
    final PlClozeChallenge c = widget.challenge;
    final int filled = _filled.where((String? s) => s != null).length;
    final bool writing = c.skill == PlSkill.writing;

    final List<InlineSpan> spans = <InlineSpan>[];
    for (int i = 0; i < c.segments.length; i++) {
      spans.add(TextSpan(text: c.segments[i]));
      if (i < c.answers.length) {
        spans.add(
          WidgetSpan(alignment: PlaceholderAlignment.middle, child: _blank(i)),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            PlTag(c.tag, icon: Icons.short_text_rounded),
            const Spacer(),
            if (writing)
              const PlPill('A2')
            else
              PlPill('$filled / ${c.answers.length} filled'),
          ],
        ),
        SizedBox(height: 10.h),
        PlHeading(c.title, subtitle: c.subtitle, size: 19),
        SizedBox(height: 14.h),
        PlCard(
          fill: writing ? Colors.white : PlColors.peach,
          border: writing ? PlColors.border : PlColors.peachBorder,
          shadow: writing ? PlColors.borderShadow : PlColors.peachBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text.rich(
                TextSpan(children: spans),
                style: PlText.body(
                  size: 14,
                  weight: FontWeight.w600,
                  height: 2,
                ),
              ),
              if (c.gloss != null) ...<Widget>[
                Divider(height: 14.h, color: PlColors.track),
                Text(c.gloss!, style: PlText.caption(size: 10)),
              ],
            ],
          ),
        ),
        SizedBox(height: 16.h),
        PlSectionLabel(
          c.bankLabel,
          trailing: writing
              ? Text(
                  'Blank #${_active + 1}',
                  style: PlText.label(color: PlColors.darkGreen, size: 9),
                )
              : null,
        ),
        SizedBox(height: 8.h),
        if (writing)
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10.h,
            crossAxisSpacing: 10.w,
            childAspectRatio: 3.6,
            children: c.wordBank.map(_bankTile).toList(),
          )
        else
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: c.wordBank.map((String w) {
              final bool used = _filled.contains(w);
              return PlChip(
                w,
                dense: true,
                tone: used ? PlTone.muted : PlTone.neutral,
                onTap: widget.locked ? null : () => _pick(w),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _bankTile(String w) {
    final bool used = _filled.contains(w);
    return PlPressable(
      onTap: widget.locked ? null : () => _pick(w),
      child: Container(
        alignment: Alignment.center,
        decoration: (used ? PlTone.muted : PlTone.neutral).decoration(
          radius: 26,
        ),
        child: Text(
          w,
          style: PlText.body(
            size: 12,
            weight: FontWeight.w700,
            color: used ? PlColors.faintText : PlColors.text,
          ),
        ),
      ),
    );
  }

  Widget _blank(int i) {
    final String? word = _filled[i];
    PlTone tone;
    if (widget.locked) {
      tone = word == widget.challenge.answers[i]
          ? PlTone.correct
          : PlTone.incorrect;
    } else if (word != null) {
      tone = PlTone.selected;
    } else {
      tone = PlTone.neutral;
    }
    final bool active = !widget.locked && i == _active;
    return GestureDetector(
      onTap: widget.locked ? null : () => setState(() => _active = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: EdgeInsets.symmetric(horizontal: 2.w),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: word == null ? Colors.white : tone.fill,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: active
                ? PlColors.darkGreen
                : (word == null ? PlColors.border : tone.border),
            width: active ? 2 : 1.4,
          ),
        ),
        child: Text(
          word ?? '_____',
          style: PlText.body(
            size: 13,
            weight: FontWeight.w800,
            color: word == null ? PlColors.faintText : tone.text,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Timed synonyms
// ---------------------------------------------------------------------------

class PlTimedSynonymBody extends PlChallengeBody<PlTimedSynonymChallenge> {
  const PlTimedSynonymBody({
    super.key,
    required super.challenge,
    required super.locked,
    required super.onAnswer,
  });

  @override
  State<PlTimedSynonymBody> createState() => _PlTimedSynonymBodyState();
}

class _PlTimedSynonymBodyState extends State<PlTimedSynonymBody> {
  static const int _seconds = 20;
  int _left = _seconds;
  int? _selected;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted || widget.locked || _selected != null) return;
      setState(() => _left--);
      if (_left <= 0) {
        t.cancel();
        widget.onAnswer(complete: true, correct: false);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PlTimedSynonymChallenge c = widget.challenge;
    final bool timeUp = _left <= 0 && _selected == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: PlTag(c.tag, icon: Icons.bolt_rounded),
              ),
            ),
            const Spacer(),
            const PlPill('2 / 4'),
            SizedBox(width: 6.w),
            PlPill(
              '00:${_left.clamp(0, 99).toString().padLeft(2, '0')}',
              icon: Icons.timer_rounded,
              fill: PlColors.peach,
              border: PlColors.peachBorder,
              color: PlColors.brown,
            ),
          ],
        ),
        SizedBox(height: 10.h),
        if (timeUp)
          ..._timeUp()
        else ...<Widget>[
          const PlHeading('Tap the matching synonym'),
          SizedBox(height: 10.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: LinearProgressIndicator(
              minHeight: 6.h,
              value: _left / _seconds,
              color: PlColors.brown,
              backgroundColor: PlColors.track,
            ),
          ),
          SizedBox(height: 12.h),
          PlCard(
            fill: PlColors.peach,
            border: PlColors.peachBorder,
            shadow: PlColors.peachBorder,
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4.w,
              runSpacing: 6.h,
              children: _passage(c),
            ),
          ),
          SizedBox(height: 14.h),
          PlSectionLabel(
            'Synonym for “${c.target}”:',
            trailing: Text(
              '+10 XP STREAK',
              style: PlText.label(color: PlColors.darkGreen, size: 8.5),
            ),
          ),
          SizedBox(height: 8.h),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10.h,
            crossAxisSpacing: 10.w,
            childAspectRatio: 3.3,
            children: <Widget>[
              for (int i = 0; i < c.options.length; i++)
                PlOptionTile(
                  text: c.options[i],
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
      ],
    );
  }

  List<Widget> _passage(PlTimedSynonymChallenge c) {
    final List<Widget> out = <Widget>[];
    for (final String token in c.passage.split(' ')) {
      final RegExpMatch? m = RegExp(r'^(.*)\*(.+)\*(.*)$').firstMatch(token);
      if (m == null) {
        out.add(
          Text(token, style: PlText.body(size: 13.5, weight: FontWeight.w600)),
        );
        continue;
      }
      final String word = m.group(2)!;
      final bool target = word == c.target;
      if (m.group(1)!.isNotEmpty) {
        out.add(Text(m.group(1)!, style: PlText.body(size: 13.5)));
      }
      out.add(
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
          decoration: BoxDecoration(
            color: target ? PlColors.darkGreen : Colors.white,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: target ? PlColors.darkGreen : PlColors.border,
            ),
          ),
          child: Text(
            word,
            style: PlText.body(
              size: 12.5,
              weight: FontWeight.w800,
              color: target ? Colors.white : PlColors.text,
            ),
          ),
        ),
      );
      if (m.group(3)!.isNotEmpty) {
        out.add(Text(m.group(3)!, style: PlText.body(size: 13.5)));
      }
    }
    return out;
  }

  List<Widget> _timeUp() {
    return <Widget>[
      SizedBox(height: 18.h),
      Center(
        child: Container(
          width: 86.w,
          height: 86.w,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: PlColors.redSoft,
          ),
          child: Icon(
            Icons.timer_off_rounded,
            size: 46.sp,
            color: PlColors.darkGreen,
          ),
        ),
      ),
      SizedBox(height: 14.h),
      Center(
        child: Text('Time’s up — keep rolling!', style: PlText.title(size: 18)),
      ),
      SizedBox(height: 14.h),
      PlCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Your Progress',
              style: PlText.body(size: 12, weight: FontWeight.w800),
            ),
            SizedBox(height: 8.h),
            const PlProgressBar(value: 0.5, height: 8),
            SizedBox(height: 10.h),
            const Row(
              children: <Widget>[
                PlPill(
                  '2 Synonyms',
                  icon: Icons.check_circle_rounded,
                  fill: PlColors.limeSoft,
                ),
                SizedBox(width: 8),
                PlPill(
                  '+20 XP',
                  icon: Icons.bolt_rounded,
                  fill: PlColors.peach,
                  border: PlColors.peachBorder,
                ),
              ],
            ),
          ],
        ),
      ),
    ];
  }
}

// ---------------------------------------------------------------------------
// Sentence jumble: drag blocks into the right order
// ---------------------------------------------------------------------------

class PlSentenceOrderBody extends PlChallengeBody<PlSentenceOrderChallenge> {
  const PlSentenceOrderBody({
    super.key,
    required super.challenge,
    required super.locked,
    required super.onAnswer,
  });

  @override
  State<PlSentenceOrderBody> createState() => _PlSentenceOrderBodyState();
}

class _PlSentenceOrderBodyState extends State<PlSentenceOrderBody> {
  late final List<int> _order = List<int>.generate(
    widget.challenge.shuffled.length,
    (int i) => i,
  );
  bool _touched = false;

  void _report() {
    final List<int> want = widget.challenge.correctOrder;
    bool correct = true;
    for (int i = 0; i < want.length; i++) {
      if (_order[i] != want[i]) correct = false;
    }
    widget.onAnswer(complete: _touched, correct: correct);
  }

  @override
  Widget build(BuildContext context) {
    final PlSentenceOrderChallenge c = widget.challenge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            PlTag(c.tag, icon: Icons.reorder_rounded),
            const Spacer(),
            const PlPill('A2'),
          ],
        ),
        SizedBox(height: 10.h),
        const PlHeading(
          'Put the story in order',
          subtitle: 'Drag the blocks to arrange Marco’s morning in order.',
        ),
        SizedBox(height: 14.h),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: _order.length,
          proxyDecorator: (Widget child, int _, Animation<double> _) =>
              Material(color: Colors.transparent, child: child),
          onReorderItem: (int from, int to) {
            if (widget.locked) return;
            setState(() {
              _order.insert(to, _order.removeAt(from));
              _touched = true;
            });
            _report();
          },
          itemBuilder: (BuildContext context, int pos) {
            final int item = _order[pos];
            PlTone tone = PlTone.neutral;
            if (widget.locked) {
              tone = c.correctOrder[pos] == item
                  ? PlTone.correct
                  : PlTone.incorrect;
            }
            return Padding(
              key: ValueKey<int>(item),
              padding: EdgeInsets.only(bottom: 10.h),
              child: ReorderableDragStartListener(
                index: pos,
                enabled: !widget.locked,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 10.h,
                  ),
                  decoration: tone.decoration(radius: 24),
                  child: Row(
                    children: <Widget>[
                      PlBadge(
                        '${pos + 1}',
                        tone: tone == PlTone.neutral ? PlTone.selected : tone,
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Text(
                          c.shuffled[item],
                          style: PlText.body(
                            size: 12,
                            weight: FontWeight.w600,
                            color: tone.text,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.drag_indicator_rounded,
                        size: 18.sp,
                        color: PlColors.faintText,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        if (!_touched && !widget.locked)
          Center(
            child: TextButton(
              onPressed: () {
                setState(() => _touched = true);
                _report();
              },
              child: Text(
                'This order looks right',
                style: PlText.body(
                  size: 12,
                  weight: FontWeight.w700,
                  color: PlColors.darkGreen,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Speed read: read before the timer ends, then answer
// ---------------------------------------------------------------------------

class PlSpeedReadBody extends PlChallengeBody<PlSpeedReadChallenge> {
  const PlSpeedReadBody({
    super.key,
    required super.challenge,
    required super.locked,
    required super.onAnswer,
  });

  @override
  State<PlSpeedReadBody> createState() => _PlSpeedReadBodyState();
}

class _PlSpeedReadBodyState extends State<PlSpeedReadBody> {
  int _elapsed = 0;
  bool _answering = false;
  int? _selected;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) return;
      if (_answering) {
        t.cancel();
        return;
      }
      setState(() => _elapsed++);
      if (_elapsed >= 15) setState(() => _answering = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PlSpeedReadChallenge c = widget.challenge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            PlTag(c.tag, icon: Icons.chrome_reader_mode_rounded),
            const Spacer(),
            PlPill(
              '00:${_elapsed.toString().padLeft(2, '0')}',
              icon: Icons.timer_rounded,
              fill: PlColors.peach,
              border: PlColors.peachBorder,
              color: PlColors.brown,
            ),
          ],
        ),
        SizedBox(height: 10.h),
        PlHeading(
          _answering ? c.question : 'Read the announcement carefully',
          subtitle: _answering
              ? 'Select the time and platform from the announcement you just read.'
              : 'Take in the details before the timer runs out.',
        ),
        SizedBox(height: 14.h),
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 250),
          crossFadeState: _answering
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          firstChild: Column(
            children: <Widget>[
              PlCard(
                padding: EdgeInsets.fromLTRB(16.w, 60.h, 16.w, 60.h),
                child: Text.rich(
                  TextSpan(children: _highlighted(c)),
                  style: PlText.body(
                    size: 15,
                    weight: FontWeight.w700,
                    height: 1.6,
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              PlButton(
                label: 'I’m ready · Answer',
                style: PlButtonStyle.lime,
                onTap: () => setState(() => _answering = true),
              ),
            ],
          ),
          secondChild: Column(
            children: <Widget>[
              for (int i = 0; i < c.options.length; i++) ...<Widget>[
                PlOptionTile(
                  text: c.options[i],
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
          ),
        ),
      ],
    );
  }

  List<InlineSpan> _highlighted(PlSpeedReadChallenge c) {
    String rest = c.passage;
    final List<InlineSpan> spans = <InlineSpan>[];
    while (rest.isNotEmpty) {
      int best = -1;
      String? hit;
      for (final String h in c.highlight) {
        final int at = rest.indexOf(h);
        if (at != -1 && (best == -1 || at < best)) {
          best = at;
          hit = h;
        }
      }
      if (hit == null) {
        spans.add(TextSpan(text: rest));
        break;
      }
      spans.add(TextSpan(text: rest.substring(0, best)));
      spans.add(
        TextSpan(
          text: hit,
          style: TextStyle(
            color: PlColors.darkGreen,
            backgroundColor: hit == c.highlight.last ? PlColors.lime : null,
          ),
        ),
      );
      rest = rest.substring(best + hit.length);
    }
    return spans;
  }
}
