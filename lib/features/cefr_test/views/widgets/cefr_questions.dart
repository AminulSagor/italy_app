import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../cefr_style.dart';
import '../../models/cefr_models.dart';
import 'cefr_common.dart';

typedef CefrCompleteCallback = void Function(bool complete);

/// Picks the body widget for a language question.
Widget buildCefrQuestion(CefrQuestion q, CefrCompleteCallback onComplete) {
  return switch (q) {
    CefrChoiceQuestion() => _ChoiceBody(q: q, onComplete: onComplete),
    CefrFillBlanksQuestion() => _FillBlanksBody(q: q, onComplete: onComplete),
    CefrTileBuildQuestion() => _TileBuildBody(q: q, onComplete: onComplete),
    CefrRankQuestion() => _RankBody(q: q, onComplete: onComplete),
    CefrCategorizeQuestion() => _CategorizeBody(q: q, onComplete: onComplete),
    CefrMatchQuestion() => _MatchBody(q: q, onComplete: onComplete),
    CefrErrorSpotQuestion() => _ErrorSpotBody(q: q, onComplete: onComplete),
    CefrAffixQuestion() => _AffixBody(q: q, onComplete: onComplete),
    CefrGridRowsQuestion() => _GridRowsBody(q: q, onComplete: onComplete),
    CefrConjugationQuestion() => _ConjugationBody(q: q, onComplete: onComplete),
    CefrSkeletonQuestion() => _SkeletonBody(q: q, onComplete: onComplete),
    CefrSegmentQuestion() => _SegmentBody(q: q, onComplete: onComplete),
    CefrWriteQuestion() => _WriteBody(q: q, onComplete: onComplete),
    CefrSynAntQuestion() => _SynAntBody(q: q, onComplete: onComplete),
  };
}

// ---------------------------------------------------------------------------
// Shared pieces
// ---------------------------------------------------------------------------

/// White question card with the green type tag on top.
class _QCard extends StatelessWidget {
  const _QCard({required this.tag, required this.child, this.trailing});

  final String tag;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return PlCard(
      padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Flexible(child: CefrTypeTag(tag)),
              if (trailing != null) ...<Widget>[const Spacer(), trailing!],
            ],
          ),
          SizedBox(height: 10.h),
          child,
        ],
      ),
    );
  }
}

/// A `___` blank inside a sentence; shows [value] once filled.
class _Blank extends StatelessWidget {
  const _Blank({
    this.value,
    this.label,
    this.active = false,
    this.onTap,
    this.size = 15,
    this.boxed = false,
  });

  final String? value;
  final String? label;
  final bool active;
  final VoidCallback? onTap;
  final double size;
  final bool boxed;

  @override
  Widget build(BuildContext context) {
    final bool filled = value != null;
    final String text = value ?? label ?? '_____';
    final TextStyle style = PlText.body(
      size: size,
      weight: FontWeight.w800,
      color: filled || active ? PlColors.darkGreen : PlColors.faintText,
    );
    if (!boxed) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: PlColors.darkGreen, width: 1.6),
            ),
          ),
          child: Text(filled ? text : '_____', style: style),
        ),
      );
    }
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: filled
              ? PlColors.paleGreen
              : active
              ? PlColors.paleGreen.withValues(alpha: 0.6)
              : PlColors.chip,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: active ? PlColors.darkGreen : PlColors.border,
            width: active ? 1.6 : 1.2,
          ),
        ),
        child: Text(text, style: style.copyWith(fontSize: (size - 2).sp)),
      ),
    );
  }
}

/// Renders a sentence where every `___` is replaced by [blank].
Widget _sentence(
  String sentence,
  Widget Function(int index) blank, {
  double size = 15,
  FontWeight weight = FontWeight.w800,
}) {
  final List<String> parts = sentence.split('___');
  final TextStyle style = PlText.body(size: size, weight: weight, height: 1.7);
  return Text.rich(
    TextSpan(
      style: style,
      children: <InlineSpan>[
        for (int i = 0; i < parts.length; i++) ...<InlineSpan>[
          TextSpan(text: parts[i]),
          if (i < parts.length - 1)
            WidgetSpan(alignment: PlaceholderAlignment.middle, child: blank(i)),
        ],
      ],
    ),
  );
}

PlTone _tone(bool selected) => selected ? PlTone.selected : PlTone.neutral;

Widget _grid(List<Widget> children, {double spacing = 10}) {
  final List<Widget> rows = <Widget>[];
  for (int i = 0; i < children.length; i += 2) {
    rows.add(
      Padding(
        padding: EdgeInsets.only(bottom: spacing.h),
        child: Row(
          children: <Widget>[
            Expanded(child: children[i]),
            SizedBox(width: spacing.w),
            Expanded(
              child: i + 1 < children.length
                  ? children[i + 1]
                  : const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }
  return Column(children: rows);
}

Widget _centerText(String text, {bool selected = false, double size = 12}) {
  return Center(
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: PlText.body(
        size: size,
        weight: FontWeight.w700,
        color: selected ? PlColors.darkGreen : PlColors.text,
      ),
    ),
  );
}

mixin _Completes<T extends StatefulWidget> on State<T> {
  CefrCompleteCallback get onComplete;
  bool get isComplete;

  void changed(VoidCallback fn) {
    setState(fn);
    onComplete(isComplete);
  }
}

// ---------------------------------------------------------------------------
// Single choice (Q01, 08, 09, 12, 18, 21, 23, 26, 27, 29)
// ---------------------------------------------------------------------------

class _ChoiceBody extends StatefulWidget {
  const _ChoiceBody({required this.q, required this.onComplete});

  final CefrChoiceQuestion q;
  final CefrCompleteCallback onComplete;

  @override
  State<_ChoiceBody> createState() => _ChoiceBodyState();
}

class _ChoiceBodyState extends State<_ChoiceBody> with _Completes<_ChoiceBody> {
  int? _selected;
  int? _morpheme;

  @override
  CefrCompleteCallback get onComplete => widget.onComplete;

  @override
  bool get isComplete =>
      _selected != null &&
      (widget.q.stem is! CefrMorphemeStem || _morpheme != null);

  String? get _picked =>
      _selected == null ? null : widget.q.options[_selected!].text;

  @override
  Widget build(BuildContext context) {
    final CefrChoiceQuestion q = widget.q;
    return Column(
      children: <Widget>[
        _QCard(tag: q.typeLabel, child: _stem(q.stem)),
        SizedBox(height: 14.h),
        _options(q),
      ],
    );
  }

  Widget _stem(CefrStem stem) {
    return switch (stem) {
      CefrSentenceStem(:final String sentence, :final String? caption) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _sentence(sentence, (_) => _Blank(value: _picked), size: 16),
            if (caption != null) ...<Widget>[
              SizedBox(height: 6.h),
              Text(caption, style: PlText.caption(size: 10.5)),
            ],
          ],
        ),
      CefrTargetStem(
        :final String prompt,
        :final String word,
        :final String? example,
      ) =>
        Center(
          child: Column(
            children: <Widget>[
              Text(prompt, style: PlText.caption(size: 11)),
              SizedBox(height: 8.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
                decoration: plChunky(
                  fill: PlColors.paleGreen,
                  border: PlColors.paleGreenBorder,
                  shadow: PlColors.paleGreenBorder,
                  radius: 12,
                  depth: 2,
                ),
                child: Text(
                  word,
                  style: PlText.title(size: 19, color: PlColors.darkGreen),
                ),
              ),
              if (example != null) ...<Widget>[
                SizedBox(height: 8.h),
                Text(example, style: PlText.caption(size: 10.5)),
              ],
            ],
          ),
        ),
      CefrChainStem(:final String prompt, :final List<String?> chain) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CefrPrompt(prompt),
          SizedBox(height: 10.h),
          Center(
            child: Column(
              children: <Widget>[
                for (int i = 0; i < chain.length; i++) ...<Widget>[
                  if (i > 0)
                    Icon(
                      Icons.arrow_downward_rounded,
                      size: 13.sp,
                      color: PlColors.mutedText,
                    ),
                  if (chain[i] == null)
                    SizedBox(
                      width: 120.w,
                      child: CefrDashedBox(
                        active: true,
                        filled: _picked != null,
                        radius: 10,
                        padding: EdgeInsets.symmetric(vertical: 6.h),
                        child: _centerText(
                          _picked ?? '_____',
                          selected: _picked != null,
                        ),
                      ),
                    )
                  else
                    Container(
                      width: 100.w,
                      padding: EdgeInsets.symmetric(vertical: 6.h),
                      decoration: plChunky(
                        fill: PlColors.chip,
                        radius: 10,
                        depth: 2,
                      ),
                      child: _centerText(chain[i]!, size: 11.5),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
      CefrMorphemeStem(:final String prompt, :final List<String> morphemes) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CefrPrompt(prompt),
            SizedBox(height: 12.h),
            Center(
              child: Wrap(
                spacing: 6.w,
                children: <Widget>[
                  for (int i = 0; i < morphemes.length; i++)
                    PlChip(
                      morphemes[i],
                      tone: _tone(_morpheme == i),
                      onTap: () => changed(() => _morpheme = i),
                    ),
                ],
              ),
            ),
          ],
        ),
      CefrCognateStem(
        :final String before,
        :final String word,
        :final String after,
        :final String question,
      ) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text.rich(
              TextSpan(
                style: PlText.body(size: 16, weight: FontWeight.w800),
                children: <InlineSpan>[
                  TextSpan(text: before),
                  TextSpan(
                    text: word,
                    style: const TextStyle(
                      decoration: TextDecoration.underline,
                      decorationColor: PlColors.orange,
                      decorationThickness: 2,
                    ),
                  ),
                  TextSpan(text: after),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            Text(question, style: PlText.caption(size: 10.5)),
          ],
        ),
      CefrQuoteStem(:final String quote, :final String caption) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: PlColors.chip,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: PlColors.border),
            ),
            child: Text(
              quote,
              style: PlText.body(
                size: 13.5,
                weight: FontWeight.w500,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
          ),
          SizedBox(height: 8.h),
          Text(caption, style: PlText.caption(size: 10.5)),
        ],
      ),
      CefrCompareStem(
        :final String left,
        :final String leftValue,
        :final String right,
        :final String rightValue,
        :final String sentence,
      ) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: _statBox(left, leftValue)),
                SizedBox(width: 8.w),
                Expanded(child: _statBox(right, rightValue)),
              ],
            ),
            SizedBox(height: 12.h),
            _sentence(sentence, (_) => _Blank(value: _picked), size: 15),
          ],
        ),
    };
  }

  Widget _statBox(String label, String value) => Container(
    padding: EdgeInsets.symmetric(vertical: 8.h),
    decoration: BoxDecoration(
      color: PlColors.chip,
      borderRadius: BorderRadius.circular(12.r),
      border: Border.all(color: PlColors.border),
    ),
    child: Column(
      children: <Widget>[
        Text(label, style: PlText.label(size: 8.5, color: PlColors.mutedText)),
        SizedBox(height: 2.h),
        Text(value, style: PlText.title(size: 15)),
      ],
    ),
  );

  Widget _options(CefrChoiceQuestion q) {
    void pick(int i) => changed(() => _selected = i);
    switch (q.layout) {
      case CefrOptionLayout.lettered:
        return Column(
          children: <Widget>[
            for (int i = 0; i < q.options.length; i++)
              Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: PlOptionTile(
                  text: q.options[i].text,
                  badge: String.fromCharCode(65 + i),
                  tone: _tone(_selected == i),
                  onTap: () => pick(i),
                ),
              ),
          ],
        );
      case CefrOptionLayout.grid:
        return _grid(<Widget>[
          for (int i = 0; i < q.options.length; i++)
            CefrSelectTile(
              selected: _selected == i,
              radius: 14,
              onTap: () => pick(i),
              child: _centerText(q.options[i].text, selected: _selected == i),
            ),
        ]);
      case CefrOptionLayout.list:
        return Column(
          children: <Widget>[
            for (int i = 0; i < q.options.length; i++)
              Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: CefrSelectTile(
                  selected: _selected == i,
                  onTap: () => pick(i),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          q.options[i].text,
                          style: PlText.body(
                            size: 12.5,
                            weight: FontWeight.w700,
                            color: _selected == i
                                ? PlColors.darkGreen
                                : PlColors.text,
                          ),
                        ),
                      ),
                      if (q.options[i].sub != null)
                        Flexible(
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 3.h,
                            ),
                            decoration: BoxDecoration(
                              color: PlColors.chip,
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Text(
                              q.options[i].sub!,
                              textAlign: TextAlign.right,
                              style: PlText.caption(size: 9.5),
                            ),
                          ),
                        )
                      else if (_selected == i)
                        const PlStatusIcon(correct: true),
                    ],
                  ),
                ),
              ),
          ],
        );
    }
  }
}

// ---------------------------------------------------------------------------
// Fill blanks / cloze (Q02, Q15)
// ---------------------------------------------------------------------------

class _FillBlanksBody extends StatefulWidget {
  const _FillBlanksBody({required this.q, required this.onComplete});

  final CefrFillBlanksQuestion q;
  final CefrCompleteCallback onComplete;

  @override
  State<_FillBlanksBody> createState() => _FillBlanksBodyState();
}

class _FillBlanksBodyState extends State<_FillBlanksBody>
    with _Completes<_FillBlanksBody> {
  late final List<String?> _filled = List<String?>.filled(
    '___'.allMatches(widget.q.sentence).length,
    null,
  );
  int _active = 0;

  @override
  CefrCompleteCallback get onComplete => widget.onComplete;

  @override
  bool get isComplete => _filled.every((String? v) => v != null);

  void _place(String word) {
    if (_filled.contains(word)) return;
    changed(() {
      _filled[_active] = word;
      final int next = _filled.indexWhere((String? v) => v == null);
      if (next >= 0) _active = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final CefrFillBlanksQuestion q = widget.q;
    return Column(
      children: <Widget>[
        _QCard(
          tag: q.typeLabel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _sentence(
                q.sentence,
                (int i) => _Blank(
                  value: _filled[i],
                  label: q.numbered ? '[${i + 1}]' : null,
                  active: _active == i,
                  boxed: true,
                  size: q.numbered ? 14 : 15,
                  onTap: () => changed(() {
                    _filled[i] = null;
                    _active = i;
                  }),
                ),
                size: q.numbered ? 14 : 15,
                weight: q.numbered ? FontWeight.w600 : FontWeight.w800,
              ),
              SizedBox(height: 6.h),
              Text(q.caption, style: PlText.caption(size: 10)),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          alignment: WrapAlignment.center,
          children: <Widget>[
            for (final String w in q.bank)
              Opacity(
                opacity: _filled.contains(w) ? 0.35 : 1,
                child: PlChip(w, onTap: () => _place(w)),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Build from tiles (Q03, Q11, Q16)
// ---------------------------------------------------------------------------

class _TileBuildBody extends StatefulWidget {
  const _TileBuildBody({required this.q, required this.onComplete});

  final CefrTileBuildQuestion q;
  final CefrCompleteCallback onComplete;

  @override
  State<_TileBuildBody> createState() => _TileBuildBodyState();
}

class _TileBuildBodyState extends State<_TileBuildBody>
    with _Completes<_TileBuildBody> {
  final List<int> _placed = <int>[];

  @override
  CefrCompleteCallback get onComplete => widget.onComplete;

  @override
  bool get isComplete => _placed.length == widget.q.tiles.length;

  @override
  Widget build(BuildContext context) {
    final CefrTileBuildQuestion q = widget.q;
    return Column(
      children: <Widget>[
        _QCard(
          tag: q.typeLabel,
          trailing: q.target == null
              ? null
              : Text(
                  q.target!,
                  style: PlText.title(size: 16, color: PlColors.darkGreen),
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (q.target != null)
                Text(q.prompt, style: PlText.caption(size: 10.5))
              else
                CefrPrompt(q.prompt, caption: q.subtitle),
              if (q.hint != null) ...<Widget>[
                SizedBox(height: 10.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 7.h,
                  ),
                  decoration: BoxDecoration(
                    color: CefrColors.yellowSoft,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: CefrColors.yellow),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 13.sp,
                        color: CefrColors.yellowText,
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          q.hint!,
                          style: PlText.caption(
                            size: 10,
                            color: CefrColors.yellowText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              SizedBox(height: 10.h),
              CefrDashedBox(
                filled: isComplete,
                active: _placed.isNotEmpty,
                minHeight: 52.h,
                child: _placed.isEmpty
                    ? Center(
                        child: Text(
                          q.placeholder,
                          textAlign: TextAlign.center,
                          style: PlText.caption(size: 10),
                        ),
                      )
                    : Wrap(
                        spacing: 6.w,
                        runSpacing: 6.h,
                        children: <Widget>[
                          for (final int i in _placed)
                            PlChip(
                              q.tiles[i],
                              dense: true,
                              tone: PlTone.selected,
                              onTap: () => changed(() => _placed.remove(i)),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          alignment: WrapAlignment.center,
          children: <Widget>[
            for (int i = 0; i < q.tiles.length; i++)
              if (!_placed.contains(i))
                PlChip(q.tiles[i], onTap: () => changed(() => _placed.add(i))),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Directional ranking (Q04)
// ---------------------------------------------------------------------------

class _RankBody extends StatefulWidget {
  const _RankBody({required this.q, required this.onComplete});

  final CefrRankQuestion q;
  final CefrCompleteCallback onComplete;

  @override
  State<_RankBody> createState() => _RankBodyState();
}

class _RankBodyState extends State<_RankBody> with _Completes<_RankBody> {
  late final List<String> _items = List<String>.of(widget.q.items);
  bool _moved = false;

  @override
  CefrCompleteCallback get onComplete => widget.onComplete;

  @override
  bool get isComplete => _moved;

  void _move(int i, int dir) {
    final int j = i + dir;
    if (j < 0 || j >= _items.length) return;
    changed(() {
      final String t = _items[i];
      _items[i] = _items[j];
      _items[j] = t;
      _moved = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final CefrRankQuestion q = widget.q;
    Widget arrow(IconData icon, VoidCallback onTap) => GestureDetector(
      onTap: onTap,
      child: Container(
        width: 24.w,
        height: 24.w,
        margin: EdgeInsets.only(left: 4.w),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: PlColors.chip,
          border: Border.all(color: PlColors.border),
        ),
        child: Icon(icon, size: 15.sp, color: PlColors.text),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _QCard(
          tag: q.typeLabel,
          child: CefrPrompt(q.prompt, caption: q.caption),
        ),
        SizedBox(height: 12.h),
        Row(
          children: <Widget>[
            Text(q.topLabel, style: PlText.label(size: 8.5)),
            const Spacer(),
            Icon(
              Icons.arrow_downward_rounded,
              size: 13.sp,
              color: PlColors.mutedText,
            ),
          ],
        ),
        SizedBox(height: 8.h),
        for (int i = 0; i < _items.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: CefrSelectTile(
              selected: false,
              child: Row(
                children: <Widget>[
                  Container(
                    width: 20.w,
                    height: 20.w,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: PlColors.chip,
                    ),
                    child: Text('${i + 1}', style: PlText.label(size: 9)),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      _items[i],
                      style: PlText.body(size: 13, weight: FontWeight.w700),
                    ),
                  ),
                  arrow(Icons.keyboard_arrow_up_rounded, () => _move(i, -1)),
                  arrow(Icons.keyboard_arrow_down_rounded, () => _move(i, 1)),
                ],
              ),
            ),
          ),
        Text(
          q.bottomLabel,
          style: PlText.label(size: 8.5, color: PlColors.darkGreen),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Grouped categorization (Q05)
// ---------------------------------------------------------------------------

class _CategorizeBody extends StatefulWidget {
  const _CategorizeBody({required this.q, required this.onComplete});

  final CefrCategorizeQuestion q;
  final CefrCompleteCallback onComplete;

  @override
  State<_CategorizeBody> createState() => _CategorizeBodyState();
}

class _CategorizeBodyState extends State<_CategorizeBody>
    with _Completes<_CategorizeBody> {
  int _bucket = 0;
  final Map<String, int> _placed = <String, int>{};

  @override
  CefrCompleteCallback get onComplete => widget.onComplete;

  @override
  bool get isComplete => _placed.length == widget.q.words.length;

  @override
  Widget build(BuildContext context) {
    final CefrCategorizeQuestion q = widget.q;
    return Column(
      children: <Widget>[
        _QCard(
          tag: q.typeLabel,
          child: CefrPrompt(q.prompt, caption: q.caption),
        ),
        SizedBox(height: 12.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (int b = 0; b < q.buckets.length; b++) ...<Widget>[
              if (b > 0) SizedBox(width: 10.w),
              Expanded(
                child: CefrSelectTile(
                  selected: _bucket == b,
                  minHeight: 96,
                  onTap: () => setState(() => _bucket = b),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        q.buckets[b],
                        style: PlText.body(
                          size: 11,
                          weight: FontWeight.w800,
                          color: _bucket == b
                              ? PlColors.darkGreen
                              : PlColors.text,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Wrap(
                        spacing: 4.w,
                        runSpacing: 4.h,
                        children: <Widget>[
                          for (final MapEntry<String, int> e in _placed.entries)
                            if (e.value == b)
                              PlChip(
                                e.key,
                                dense: true,
                                tone: PlTone.selected,
                                onTap: () =>
                                    changed(() => _placed.remove(e.key)),
                              ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          alignment: WrapAlignment.center,
          children: <Widget>[
            for (final String w in q.words)
              if (!_placed.containsKey(w))
                PlChip(
                  w,
                  dense: true,
                  onTap: () => changed(() => _placed[w] = _bucket),
                ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Matching (Q06, Q19, Q22)
// ---------------------------------------------------------------------------

const List<CefrTone> _pairTones = <CefrTone>[
  CefrTone.green,
  CefrTone.blue,
  CefrTone.purple,
  CefrTone.yellow,
];

class _MatchBody extends StatefulWidget {
  const _MatchBody({required this.q, required this.onComplete});

  final CefrMatchQuestion q;
  final CefrCompleteCallback onComplete;

  @override
  State<_MatchBody> createState() => _MatchBodyState();
}

class _MatchBodyState extends State<_MatchBody> with _Completes<_MatchBody> {
  int? _left;
  final Map<int, int> _pairs = <int, int>{};

  @override
  CefrCompleteCallback get onComplete => widget.onComplete;

  @override
  bool get isComplete => _pairs.length == widget.q.left.length;

  void _tapRight(int r) {
    if (_left == null) return;
    changed(() {
      _pairs.removeWhere((int _, int v) => v == r);
      _pairs[_left!] = r;
      _left = null;
    });
  }

  Widget _tile(
    String text,
    CefrTone? tone,
    bool active,
    VoidCallback onTap, {
    bool center = false,
  }) {
    return PlPressable(
      onTap: onTap,
      depth: 2,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        constraints: BoxConstraints(minHeight: 36.h),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
        decoration: plChunky(
          fill: tone?.fill ?? (active ? PlColors.paleGreen : Colors.white),
          border:
              tone?.border ?? (active ? PlColors.darkGreen : PlColors.border),
          shadow: tone?.border ?? PlColors.borderShadow,
          radius: 10,
          depth: 2.5,
        ),
        alignment: center ? Alignment.center : Alignment.centerLeft,
        child: Text(
          text,
          textAlign: center ? TextAlign.center : TextAlign.left,
          style: PlText.body(
            size: center ? 13 : 11,
            weight: FontWeight.w700,
            color: tone?.text ?? PlColors.text,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CefrMatchQuestion q = widget.q;
    CefrTone? rightTone(int r) {
      for (final MapEntry<int, int> e in _pairs.entries) {
        if (e.value == r) return _pairTones[e.key % _pairTones.length];
      }
      return null;
    }

    return Column(
      children: <Widget>[
        _QCard(tag: q.typeLabel, child: CefrPrompt(q.prompt)),
        SizedBox(height: 12.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < q.left.length; i++)
                    Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: _tile(
                        q.left[i],
                        _pairs.containsKey(i)
                            ? _pairTones[i % _pairTones.length]
                            : null,
                        _left == i,
                        () => setState(() => _left = _left == i ? null : i),
                        center: q.centerLeft,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                children: <Widget>[
                  for (int r = 0; r < q.right.length; r++)
                    Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: _tile(
                        q.right[r],
                        rightTone(r),
                        false,
                        () => _tapRight(r),
                        center: q.centerLeft,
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
}

// ---------------------------------------------------------------------------
// Error spotting (Q07)
// ---------------------------------------------------------------------------

class _ErrorSpotBody extends StatefulWidget {
  const _ErrorSpotBody({required this.q, required this.onComplete});

  final CefrErrorSpotQuestion q;
  final CefrCompleteCallback onComplete;

  @override
  State<_ErrorSpotBody> createState() => _ErrorSpotBodyState();
}

class _ErrorSpotBodyState extends State<_ErrorSpotBody>
    with _Completes<_ErrorSpotBody> {
  int? _selected;

  @override
  CefrCompleteCallback get onComplete => widget.onComplete;

  @override
  bool get isComplete => _selected != null;

  @override
  Widget build(BuildContext context) {
    final CefrErrorSpotQuestion q = widget.q;
    return _QCard(
      tag: q.typeLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CefrPrompt(q.prompt),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 8.h,
            children: <Widget>[
              for (int i = 0; i < q.segments.length; i++)
                PlPressable(
                  onTap: () => changed(() => _selected = i),
                  depth: 2,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 6.h,
                    ),
                    decoration: plChunky(
                      fill: _selected == i ? PlColors.redSoft : PlColors.chip,
                      border: _selected == i ? PlColors.red : PlColors.border,
                      shadow: _selected == i
                          ? PlColors.redBorder
                          : PlColors.borderShadow,
                      radius: 20,
                      depth: 2,
                    ),
                    child: Text(
                      q.segments[i],
                      style: PlText.body(
                        size: 14,
                        weight: FontWeight.w700,
                        color: _selected == i ? PlColors.red : PlColors.text,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(q.caption, style: PlText.caption(size: 10)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Prefix-suffix blocks (Q10)
// ---------------------------------------------------------------------------

class _AffixBody extends StatefulWidget {
  const _AffixBody({required this.q, required this.onComplete});

  final CefrAffixQuestion q;
  final CefrCompleteCallback onComplete;

  @override
  State<_AffixBody> createState() => _AffixBodyState();
}

class _AffixBodyState extends State<_AffixBody> with _Completes<_AffixBody> {
  String? _prefix;
  String? _suffix;

  @override
  CefrCompleteCallback get onComplete => widget.onComplete;

  @override
  bool get isComplete => _prefix != null && _suffix != null;

  Widget _slot(String? v) => SizedBox(
    width: 44.w,
    child: CefrDashedBox(
      radius: 20,
      filled: v != null,
      active: true,
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: _centerText(v ?? '___', selected: v != null, size: 11),
    ),
  );

  Widget _row(
    String label,
    List<String> items,
    String? sel,
    ValueChanged<String> onPick,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: PlText.label(size: 8.5, color: PlColors.mutedText)),
        SizedBox(height: 6.h),
        Row(
          children: <Widget>[
            for (int i = 0; i < items.length; i++) ...<Widget>[
              if (i > 0) SizedBox(width: 8.w),
              Expanded(
                child: CefrSelectTile(
                  selected: sel == items[i],
                  radius: 30,
                  minHeight: 36,
                  onTap: () => onPick(items[i]),
                  child: _centerText(items[i], selected: sel == items[i]),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final CefrAffixQuestion q = widget.q;
    return Column(
      children: <Widget>[
        _QCard(
          tag: q.typeLabel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CefrPrompt(q.prompt),
              SizedBox(height: 10.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  color: PlColors.chip,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: PlColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    _slot(_prefix),
                    SizedBox(width: 8.w),
                    Text(q.root, style: PlText.title(size: 16)),
                    SizedBox(width: 8.w),
                    _slot(_suffix),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        _row(
          'PREFIX',
          q.prefixes,
          _prefix,
          (String v) => changed(() => _prefix = v),
        ),
        SizedBox(height: 12.h),
        _row(
          'SUFFIX',
          q.suffixes,
          _suffix,
          (String v) => changed(() => _suffix = v),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Row grids (Q13, Q20)
// ---------------------------------------------------------------------------

class _GridRowsBody extends StatefulWidget {
  const _GridRowsBody({required this.q, required this.onComplete});

  final CefrGridRowsQuestion q;
  final CefrCompleteCallback onComplete;

  @override
  State<_GridRowsBody> createState() => _GridRowsBodyState();
}

class _GridRowsBodyState extends State<_GridRowsBody>
    with _Completes<_GridRowsBody> {
  late final List<int?> _sel = List<int?>.filled(widget.q.rows.length, null);

  @override
  CefrCompleteCallback get onComplete => widget.onComplete;

  @override
  bool get isComplete => _sel.every((int? v) => v != null);

  @override
  Widget build(BuildContext context) {
    final CefrGridRowsQuestion q = widget.q;
    return Column(
      children: <Widget>[
        _QCard(tag: q.typeLabel, child: CefrPrompt(q.prompt)),
        SizedBox(height: 12.h),
        for (int r = 0; r < q.rows.length; r++)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: _row(q, r),
          ),
      ],
    );
  }

  Widget _row(CefrGridRowsQuestion q, int r) {
    final CefrGridRow row = q.rows[r];
    final String? picked = _sel[r] == null ? null : row.choices[_sel[r]!];
    final Widget sentence = _sentence(
      '${q.numbered ? '${r + 1}. ' : ''}${row.sentence}',
      (_) => _Blank(value: picked, size: 13),
      size: 13,
      weight: FontWeight.w700,
    );
    final List<Widget> chips = <Widget>[
      for (int i = 0; i < row.choices.length; i++)
        PlChip(
          row.choices[i],
          dense: true,
          tone: _tone(_sel[r] == i),
          onTap: () => changed(() => _sel[r] = i),
        ),
    ];
    return CefrSelectTile(
      selected: _sel[r] != null,
      padding: EdgeInsets.all(10.w),
      child: q.inline
          ? Row(
              children: <Widget>[
                Expanded(child: sentence),
                for (final Widget c in chips) ...<Widget>[
                  SizedBox(width: 4.w),
                  c,
                ],
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                sentence,
                SizedBox(height: 6.h),
                Row(
                  children: <Widget>[
                    for (int i = 0; i < chips.length; i++) ...<Widget>[
                      if (i > 0) SizedBox(width: 6.w),
                      Expanded(child: chips[i]),
                    ],
                  ],
                ),
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Conjugation ladder (Q14)
// ---------------------------------------------------------------------------

class _ConjugationBody extends StatefulWidget {
  const _ConjugationBody({required this.q, required this.onComplete});

  final CefrConjugationQuestion q;
  final CefrCompleteCallback onComplete;

  @override
  State<_ConjugationBody> createState() => _ConjugationBodyState();
}

class _ConjugationBodyState extends State<_ConjugationBody>
    with _Completes<_ConjugationBody> {
  final Map<int, int> _sel = <int, int>{};

  @override
  CefrCompleteCallback get onComplete => widget.onComplete;

  @override
  bool get isComplete =>
      _sel.length ==
      widget.q.rows.where((CefrConjugationRow r) => r.choices != null).length;

  @override
  Widget build(BuildContext context) {
    final CefrConjugationQuestion q = widget.q;
    return Column(
      children: <Widget>[
        _QCard(
          tag: q.typeLabel,
          trailing: Text(q.caption, style: PlText.caption(size: 9.5)),
          child: Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(text: q.verb, style: PlText.title(size: 18)),
                TextSpan(text: ' ${q.tense}', style: PlText.caption(size: 12)),
              ],
            ),
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          decoration: plChunky(radius: 14, depth: 3),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              for (int i = 0; i < q.rows.length; i++)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: q.rows[i].choices != null
                        ? CefrColors.paleCard
                        : Colors.white,
                    border: i == 0
                        ? null
                        : const Border(top: BorderSide(color: PlColors.track)),
                  ),
                  child: Row(
                    children: <Widget>[
                      Text(
                        q.rows[i].pronoun,
                        style: PlText.body(
                          size: 11.5,
                          color: q.rows[i].choices != null
                              ? PlColors.darkGreen
                              : PlColors.mutedText,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      if (q.rows[i].choices == null)
                        Text(
                          q.rows[i].form!,
                          style: PlText.body(size: 13, weight: FontWeight.w800),
                        )
                      else
                        for (
                          int c = 0;
                          c < q.rows[i].choices!.length;
                          c++
                        ) ...<Widget>[
                          SizedBox(width: 6.w),
                          PlChip(
                            q.rows[i].choices![c],
                            dense: true,
                            tone: _tone(_sel[i] == c),
                            onTap: () => changed(() => _sel[i] = c),
                          ),
                        ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Structural skeleton (Q17)
// ---------------------------------------------------------------------------

class _SkeletonBody extends StatefulWidget {
  const _SkeletonBody({required this.q, required this.onComplete});

  final CefrSkeletonQuestion q;
  final CefrCompleteCallback onComplete;

  @override
  State<_SkeletonBody> createState() => _SkeletonBodyState();
}

class _SkeletonBodyState extends State<_SkeletonBody>
    with _Completes<_SkeletonBody> {
  final Map<int, String> _filled = <int, String>{};

  @override
  CefrCompleteCallback get onComplete => widget.onComplete;

  @override
  bool get isComplete =>
      _filled.length ==
      widget.q.slots.where((CefrSkeletonSlot s) => s.fixed == null).length;

  @override
  Widget build(BuildContext context) {
    final CefrSkeletonQuestion q = widget.q;
    return Column(
      children: <Widget>[
        _QCard(
          tag: q.typeLabel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CefrPrompt(q.prompt),
              SizedBox(height: 10.h),
              Row(
                children: <Widget>[
                  for (int s = 0; s < q.slots.length; s++) ...<Widget>[
                    if (s > 0) SizedBox(width: 6.w),
                    Expanded(child: _slot(q.slots[s], s)),
                  ],
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        _grid(<Widget>[
          for (final (String text, int slot) in q.options)
            CefrSelectTile(
              selected: _filled[slot] == text,
              radius: 30,
              minHeight: 38,
              onTap: () => changed(() => _filled[slot] = text),
              child: _centerText(text, selected: _filled[slot] == text),
            ),
        ]),
      ],
    );
  }

  Widget _slot(CefrSkeletonSlot slot, int index) {
    final String? value = slot.fixed ?? _filled[index];
    final Widget content = Column(
      children: <Widget>[
        Text(
          slot.label,
          style: PlText.label(
            size: 7.5,
            color: slot.fixed != null ? PlColors.mutedText : PlColors.darkGreen,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value ?? '___',
          style: PlText.body(
            size: 13,
            weight: FontWeight.w800,
            color: slot.fixed != null || value == null
                ? PlColors.text
                : PlColors.darkGreen,
          ),
        ),
      ],
    );
    if (slot.fixed != null) {
      return Container(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        decoration: plChunky(fill: PlColors.chip, radius: 12, depth: 2),
        child: Center(child: content),
      );
    }
    return CefrDashedBox(
      active: true,
      filled: value != null,
      padding: EdgeInsets.symmetric(vertical: 8.h),
      onTap: () => changed(() => _filled.remove(index)),
      child: Center(child: content),
    );
  }
}

// ---------------------------------------------------------------------------
// Boundary segmentation (Q24)
// ---------------------------------------------------------------------------

class _SegmentBody extends StatefulWidget {
  const _SegmentBody({required this.q, required this.onComplete});

  final CefrSegmentQuestion q;
  final CefrCompleteCallback onComplete;

  @override
  State<_SegmentBody> createState() => _SegmentBodyState();
}

class _SegmentBodyState extends State<_SegmentBody>
    with _Completes<_SegmentBody> {
  final Set<int> _breaks = <int>{};

  @override
  CefrCompleteCallback get onComplete => widget.onComplete;

  @override
  bool get isComplete => _breaks.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final CefrSegmentQuestion q = widget.q;
    return _QCard(
      tag: q.typeLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CefrPrompt(q.prompt),
          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: PlColors.chip,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: PlColors.border),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 8.h,
              children: <Widget>[
                for (int i = 0; i < q.segments.length; i++) ...<Widget>[
                  Text(q.segments[i], style: PlText.title(size: 17)),
                  if (i < q.segments.length - 1)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => changed(() {
                        if (!_breaks.remove(i)) _breaks.add(i);
                      }),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6.w),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: _breaks.contains(i) ? 3.w : 6.w,
                          height: _breaks.contains(i) ? 22.h : 6.w,
                          decoration: BoxDecoration(
                            color: _breaks.contains(i)
                                ? PlColors.darkGreen
                                : PlColors.faintText,
                            borderRadius: BorderRadius.circular(3.r),
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          SizedBox(height: 10.h),
          Center(
            child: Text(
              q.caption,
              textAlign: TextAlign.center,
              style: PlText.caption(size: 10),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Written answers (Q25, Q30)
// ---------------------------------------------------------------------------

class _WriteBody extends StatefulWidget {
  const _WriteBody({required this.q, required this.onComplete});

  final CefrWriteQuestion q;
  final CefrCompleteCallback onComplete;

  @override
  State<_WriteBody> createState() => _WriteBodyState();
}

class _WriteBodyState extends State<_WriteBody> with _Completes<_WriteBody> {
  final TextEditingController _text = TextEditingController();

  int get _words => _text.text
      .trim()
      .split(RegExp(r'\s+'))
      .where((String w) => w.isNotEmpty)
      .length;

  @override
  CefrCompleteCallback get onComplete => widget.onComplete;

  @override
  bool get isComplete =>
      _words >= widget.q.minWords && _words <= widget.q.maxWords;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CefrWriteQuestion q = widget.q;
    final bool summary = q.mode == CefrWriteMode.summary;
    final bool over = _words > q.maxWords;

    final Widget input = TextField(
      controller: _text,
      minLines: summary ? 2 : 1,
      maxLines: 4,
      onChanged: (_) => changed(() {}),
      style: PlText.body(size: 13, weight: FontWeight.w600),
      decoration: InputDecoration(
        isDense: true,
        hintText: q.placeholder,
        hintStyle: PlText.caption(size: 12),
        filled: true,
        fillColor: summary ? PlColors.chip : CefrColors.paleCard,
        contentPadding: EdgeInsets.all(12.w),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: PlColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(
            color: summary ? PlColors.border : PlColors.paleGreenBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: PlColors.darkGreen, width: 1.5),
        ),
      ),
    );

    return _QCard(
      tag: q.typeLabel,
      trailing: summary
          ? CefrToneChip(
              'Max ${q.maxWords} words',
              tone: CefrTone.yellow,
              size: 8.5,
              bordered: true,
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (summary) ...<Widget>[
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: PlColors.chip,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: PlColors.border),
              ),
              child: Text(q.source, style: PlText.body(size: 12.5)),
            ),
            SizedBox(height: 12.h),
            Row(
              children: <Widget>[
                Text(q.sourceLabel, style: PlText.label(size: 8.5)),
                const Spacer(),
                Text(
                  '$_words / ${q.maxWords} words',
                  style: PlText.label(
                    size: 8.5,
                    color: over ? PlColors.red : PlColors.mutedText,
                  ),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            input,
          ] else ...<Widget>[
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: PlColors.chip,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: PlColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    q.sourceLabel,
                    style: PlText.label(size: 8, color: PlColors.mutedText),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    q.source,
                    style: PlText.body(size: 14, weight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.arrow_downward_rounded,
                    size: 13.sp,
                    color: PlColors.darkGreen,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    q.transformLabel ?? '',
                    style: PlText.label(size: 8.5, color: PlColors.darkGreen),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            input,
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Synonym–antonym matrix (Q28)
// ---------------------------------------------------------------------------

class _SynAntBody extends StatefulWidget {
  const _SynAntBody({required this.q, required this.onComplete});

  final CefrSynAntQuestion q;
  final CefrCompleteCallback onComplete;

  @override
  State<_SynAntBody> createState() => _SynAntBodyState();
}

class _SynAntBodyState extends State<_SynAntBody> with _Completes<_SynAntBody> {
  int? _syn;
  int? _ant;

  @override
  CefrCompleteCallback get onComplete => widget.onComplete;

  @override
  bool get isComplete => _syn != null && _ant != null;

  Widget _column(
    String title,
    List<String> items,
    int? sel,
    bool green,
    ValueChanged<int> onPick,
  ) {
    return Container(
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: green ? CefrColors.paleCard : const Color(0xFFFFF5F3),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: green ? PlColors.paleGreenBorder : PlColors.redBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: PlText.label(
              size: 8,
              color: green ? PlColors.darkGreen : PlColors.red,
            ),
          ),
          SizedBox(height: 8.h),
          for (int i = 0; i < items.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: 6.h),
              child: CefrSelectTile(
                selected: sel == i,
                radius: 30,
                minHeight: 32,
                padding: EdgeInsets.symmetric(vertical: 6.h),
                onTap: () => onPick(i),
                child: _centerText(items[i], selected: sel == i, size: 11),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CefrSynAntQuestion q = widget.q;
    return Column(
      children: <Widget>[
        _QCard(
          tag: q.typeLabel,
          trailing: Text(q.caption, style: PlText.caption(size: 9.5)),
          child: Text(q.word, style: PlText.title(size: 18)),
        ),
        SizedBox(height: 12.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _column(
                'SINONIMO (SAME)',
                q.synonyms,
                _syn,
                true,
                (int i) => changed(() => _syn = i),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _column(
                'CONTRARIO (OPPOSITE)',
                q.antonyms,
                _ant,
                false,
                (int i) => changed(() => _ant = i),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
