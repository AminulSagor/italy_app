import 'package:flutter/material.dart';

import '../cefr_style.dart';

// ---------------------------------------------------------------------------
// Plans & checkout
// ---------------------------------------------------------------------------

enum CefrBilling { monthly, quarterly }

enum CefrPayMethod { card, applePay, payPal }

class CefrPlanFeature {
  const CefrPlanFeature(this.icon, this.label);

  final IconData icon;
  final String label;
}

class CefrPlan {
  const CefrPlan({
    required this.id,
    required this.name,
    required this.quota,
    required this.quarterlyQuota,
    required this.monthlyPrice,
    required this.quarterlyMonthlyPrice,
    required this.features,
    this.quotaTone = CefrTone.green,
    this.bestValue = false,
  });

  final String id;
  final String name;
  final String quota;
  final String quarterlyQuota;
  final double monthlyPrice;

  /// Per-month price when billed every 3 months.
  final double quarterlyMonthlyPrice;
  final List<CefrPlanFeature> features;
  final CefrTone quotaTone;
  final bool bestValue;

  double get quarterlyTotal => quarterlyMonthlyPrice * 3;
  double get quarterlyFull => monthlyPrice * 3;
  double get quarterlySaving => quarterlyFull - quarterlyTotal;
  double get monthlySaving => monthlyPrice - quarterlyMonthlyPrice;
}

// ---------------------------------------------------------------------------
// Speaking & results
// ---------------------------------------------------------------------------

class CefrSpeakingPrompt {
  const CefrSpeakingPrompt({required this.topic, required this.text});

  final String topic;
  final String text;
}

class CefrSkillResult {
  const CefrSkillResult({
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.tone,
    required this.level,
    required this.percent,
    required this.detailLevel,
    required this.strength,
    required this.improve,
  });

  final String name;
  final String subtitle;
  final IconData icon;
  final CefrTone tone;
  final String level;
  final double percent;
  final String detailLevel;
  final String strength;
  final String improve;
}

class CefrScoreWeight {
  const CefrScoreWeight(this.icon, this.label, this.percent, this.tone);

  final IconData icon;
  final String label;
  final String percent;
  final CefrTone tone;
}

// ---------------------------------------------------------------------------
// Language questions
// ---------------------------------------------------------------------------

/// Base for the 30 "Language Questions". [typeLabel] is the small green tag
/// on the card (e.g. MULTIPLE CHOICE); [category] is the coloured chip shown
/// next to "Question n of 30"; [footer] is the hint under Continue.
sealed class CefrQuestion {
  const CefrQuestion({
    required this.typeLabel,
    required this.category,
    required this.categoryTone,
    required this.footer,
  });

  final String typeLabel;
  final String category;
  final CefrTone categoryTone;
  final String footer;
}

class CefrOption {
  const CefrOption(this.text, {this.sub});

  final String text;
  final String? sub;
}

enum CefrOptionLayout { lettered, list, grid }

/// The "stem" drawn on the card above a single-choice answer list.
sealed class CefrStem {
  const CefrStem();
}

/// Bold sentence containing a `___` blank, plus a short caption.
class CefrSentenceStem extends CefrStem {
  const CefrSentenceStem(this.sentence, {this.caption});

  final String sentence;
  final String? caption;
}

/// Centred prompt with a highlighted target word and example sentence.
class CefrTargetStem extends CefrStem {
  const CefrTargetStem({
    required this.prompt,
    required this.word,
    this.example,
  });

  final String prompt;
  final String word;
  final String? example;
}

/// Vertical chain of words with one missing link (`null`).
class CefrChainStem extends CefrStem {
  const CefrChainStem({required this.prompt, required this.chain});

  final String prompt;
  final List<String?> chain;
}

/// Morpheme chips; the learner must tap one before choosing a meaning.
class CefrMorphemeStem extends CefrStem {
  const CefrMorphemeStem({required this.prompt, required this.morphemes});

  final String prompt;
  final List<String> morphemes;
}

/// Quote with one underlined "false friend" word.
class CefrCognateStem extends CefrStem {
  const CefrCognateStem({
    required this.before,
    required this.word,
    required this.after,
    required this.question,
  });

  final String before;
  final String word;
  final String after;
  final String question;
}

/// Grey quote box + caption (register identification).
class CefrQuoteStem extends CefrStem {
  const CefrQuoteStem({required this.quote, required this.caption});

  final String quote;
  final String caption;
}

/// Two stat boxes + sentence with a blank (comparatives).
class CefrCompareStem extends CefrStem {
  const CefrCompareStem({
    required this.left,
    required this.leftValue,
    required this.right,
    required this.rightValue,
    required this.sentence,
  });

  final String left;
  final String leftValue;
  final String right;
  final String rightValue;
  final String sentence;
}

class CefrChoiceQuestion extends CefrQuestion {
  const CefrChoiceQuestion({
    required super.typeLabel,
    required super.category,
    required super.categoryTone,
    required super.footer,
    required this.stem,
    required this.options,
    this.layout = CefrOptionLayout.list,
  });

  final CefrStem stem;
  final List<CefrOption> options;
  final CefrOptionLayout layout;
}

/// Sentence with several blanks filled from a word bank. When [numbered] the
/// gaps render as [1] [2] [3] (cloze passage).
class CefrFillBlanksQuestion extends CefrQuestion {
  const CefrFillBlanksQuestion({
    required super.typeLabel,
    required super.category,
    required super.categoryTone,
    required super.footer,
    required this.sentence,
    required this.bank,
    required this.caption,
    this.numbered = false,
  });

  final String sentence;
  final List<String> bank;
  final String caption;
  final bool numbered;
}

/// Tap tiles to build an answer (unscramble, definitions, idioms).
class CefrTileBuildQuestion extends CefrQuestion {
  const CefrTileBuildQuestion({
    required super.typeLabel,
    required super.category,
    required super.categoryTone,
    required super.footer,
    required this.prompt,
    required this.tiles,
    required this.placeholder,
    this.subtitle,
    this.target,
    this.hint,
  });

  final String prompt;
  final String? subtitle;
  final String? target;
  final String? hint;
  final String placeholder;
  final List<String> tiles;
}

class CefrRankQuestion extends CefrQuestion {
  const CefrRankQuestion({
    required super.typeLabel,
    required super.category,
    required super.categoryTone,
    required super.footer,
    required this.prompt,
    required this.caption,
    required this.items,
    required this.topLabel,
    required this.bottomLabel,
  });

  final String prompt;
  final String caption;
  final List<String> items;
  final String topLabel;
  final String bottomLabel;
}

class CefrCategorizeQuestion extends CefrQuestion {
  const CefrCategorizeQuestion({
    required super.typeLabel,
    required super.category,
    required super.categoryTone,
    required super.footer,
    required this.prompt,
    required this.caption,
    required this.buckets,
    required this.words,
  });

  final String prompt;
  final String caption;
  final List<String> buckets;
  final List<String> words;
}

class CefrMatchQuestion extends CefrQuestion {
  const CefrMatchQuestion({
    required super.typeLabel,
    required super.category,
    required super.categoryTone,
    required super.footer,
    required this.prompt,
    required this.left,
    required this.right,
    this.centerLeft = false,
  });

  final String prompt;
  final List<String> left;
  final List<String> right;
  final bool centerLeft;
}

class CefrErrorSpotQuestion extends CefrQuestion {
  const CefrErrorSpotQuestion({
    required super.typeLabel,
    required super.category,
    required super.categoryTone,
    required super.footer,
    required this.prompt,
    required this.segments,
    required this.caption,
  });

  final String prompt;
  final List<String> segments;
  final String caption;
}

class CefrAffixQuestion extends CefrQuestion {
  const CefrAffixQuestion({
    required super.typeLabel,
    required super.category,
    required super.categoryTone,
    required super.footer,
    required this.prompt,
    required this.root,
    required this.prefixes,
    required this.suffixes,
  });

  final String prompt;
  final String root;
  final List<String> prefixes;
  final List<String> suffixes;
}

class CefrGridRow {
  const CefrGridRow(this.sentence, this.choices);

  /// Sentence containing one `___` blank.
  final String sentence;
  final List<String> choices;
}

/// Several rows, each with its own small choice set.
class CefrGridRowsQuestion extends CefrQuestion {
  const CefrGridRowsQuestion({
    required super.typeLabel,
    required super.category,
    required super.categoryTone,
    required super.footer,
    required this.prompt,
    required this.rows,
    this.inline = false,
    this.numbered = false,
  });

  final String prompt;
  final List<CefrGridRow> rows;

  /// Choices on the right of the sentence instead of underneath.
  final bool inline;
  final bool numbered;
}

class CefrConjugationRow {
  const CefrConjugationRow(this.pronoun, {this.form, this.choices});

  final String pronoun;
  final String? form;
  final List<String>? choices;
}

class CefrConjugationQuestion extends CefrQuestion {
  const CefrConjugationQuestion({
    required super.typeLabel,
    required super.category,
    required super.categoryTone,
    required super.footer,
    required this.verb,
    required this.tense,
    required this.caption,
    required this.rows,
  });

  final String verb;
  final String tense;
  final String caption;
  final List<CefrConjugationRow> rows;
}

class CefrSkeletonSlot {
  const CefrSkeletonSlot(this.label, {this.fixed});

  final String label;
  final String? fixed;
}

class CefrSkeletonQuestion extends CefrQuestion {
  const CefrSkeletonQuestion({
    required super.typeLabel,
    required super.category,
    required super.categoryTone,
    required super.footer,
    required this.prompt,
    required this.slots,
    required this.options,
  });

  final String prompt;
  final List<CefrSkeletonSlot> slots;

  /// Each option names the slot index it belongs to.
  final List<(String, int)> options;
}

class CefrSegmentQuestion extends CefrQuestion {
  const CefrSegmentQuestion({
    required super.typeLabel,
    required super.category,
    required super.categoryTone,
    required super.footer,
    required this.prompt,
    required this.segments,
    required this.caption,
  });

  final String prompt;
  final List<String> segments;
  final String caption;
}

enum CefrWriteMode { summary, transform }

class CefrWriteQuestion extends CefrQuestion {
  const CefrWriteQuestion({
    required super.typeLabel,
    required super.category,
    required super.categoryTone,
    required super.footer,
    required this.mode,
    required this.source,
    required this.sourceLabel,
    required this.placeholder,
    this.minWords = 2,
    this.maxWords = 8,
    this.transformLabel,
  });

  final CefrWriteMode mode;
  final String source;
  final String sourceLabel;
  final String placeholder;
  final int minWords;
  final int maxWords;
  final String? transformLabel;
}

class CefrSynAntQuestion extends CefrQuestion {
  const CefrSynAntQuestion({
    required super.typeLabel,
    required super.category,
    required super.categoryTone,
    required super.footer,
    required this.word,
    required this.caption,
    required this.synonyms,
    required this.antonyms,
  });

  final String word;
  final String caption;
  final List<String> synonyms;
  final List<String> antonyms;
}
