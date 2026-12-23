import 'package:flutter/material.dart';

enum PlSkill { reading, listening, speaking, writing }

extension PlSkillInfo on PlSkill {
  String get label => switch (this) {
    PlSkill.reading => 'Reading',
    PlSkill.listening => 'Listening',
    PlSkill.speaking => 'Speaking',
    PlSkill.writing => 'Writing',
  };

  String get shortLabel => switch (this) {
    PlSkill.reading => 'Read',
    PlSkill.listening => 'Listen',
    PlSkill.speaking => 'Speak',
    PlSkill.writing => 'Write',
  };

  IconData get icon => switch (this) {
    PlSkill.reading => Icons.menu_book_rounded,
    PlSkill.listening => Icons.headphones_rounded,
    PlSkill.speaking => Icons.mic_rounded,
    PlSkill.writing => Icons.edit_note_rounded,
  };
}

// ---------------------------------------------------------------------------
// Map
// ---------------------------------------------------------------------------

enum PlNodeStatus { done, skipped, active, locked }

class PlMilestone {
  const PlMilestone({
    required this.number,
    required this.title,
    required this.icon,
    required this.status,
    this.progress = 0,
    this.alignRight = false,
    this.isFinale = false,
  });

  final int number;
  final String title;
  final IconData icon;
  final PlNodeStatus status;
  final double progress;
  final bool alignRight;
  final bool isFinale;
}

enum PlRegionState { done, active, upcoming }

class PlRegion {
  const PlRegion({
    required this.index,
    required this.category,
    required this.title,
    required this.icon,
    required this.state,
    required this.badge,
    required this.milestones,
    this.aheadLabel,
  });

  final int index;
  final String category;
  final String title;
  final IconData icon;
  final PlRegionState state;
  final String badge;
  final List<PlMilestone> milestones;

  /// Label of the connector pill shown below the region ("Next stop · Transit").
  final String? aheadLabel;
}

// ---------------------------------------------------------------------------
// Challenges
// ---------------------------------------------------------------------------

/// Base data shared by every challenge screen.
abstract class PlChallenge {
  const PlChallenge({
    required this.id,
    required this.skill,
    required this.tag,
    required this.name,
    required this.xp,
    required this.checkLabel,
    required this.successTitle,
    required this.successDetail,
    required this.failDetail,
  });

  final String id;
  final PlSkill skill;

  /// Uppercase tag pill, e.g. "LISTENING · AL BAR".
  final String tag;

  /// Short name used in the trail summary breakdown.
  final String name;
  final int xp;
  final String checkLabel;
  final String successTitle;
  final String successDetail;
  final String failDetail;
}

class PlOption {
  const PlOption(this.text, {this.subtitle, this.icon});

  final String text;
  final String? subtitle;
  final IconData? icon;
}

// Listening --------------------------------------------------------------

class PlAudioMcqChallenge extends PlChallenge {
  const PlAudioMcqChallenge({
    required super.id,
    required super.tag,
    required super.name,
    required super.xp,
    required super.successTitle,
    required super.successDetail,
    required super.failDetail,
    required this.question,
    required this.questionGloss,
    required this.options,
    required this.correctIndex,
    required this.duration,
    this.withSpeedToggle = false,
    super.checkLabel = 'Check answer',
  }) : super(skill: PlSkill.listening);

  final String question;
  final String questionGloss;
  final List<PlOption> options;
  final int correctIndex;
  final String duration;
  final bool withSpeedToggle;
}

class PlSentenceMatchChallenge extends PlChallenge {
  const PlSentenceMatchChallenge({
    required super.id,
    required super.tag,
    required super.name,
    required super.xp,
    required super.successTitle,
    required super.successDetail,
    required super.failDetail,
    required this.sentences,
    required this.correctIndex,
    super.checkLabel = 'Check matches',
  }) : super(skill: PlSkill.listening);

  final List<String> sentences;
  final int correctIndex;
}

class PlListenFillChallenge extends PlChallenge {
  const PlListenFillChallenge({
    required super.id,
    required super.tag,
    required super.name,
    required super.xp,
    required super.successTitle,
    required super.successDetail,
    required super.failDetail,
    required this.before,
    required this.after,
    required this.gloss,
    required this.chips,
    required this.correctIndex,
    super.checkLabel = 'Check answer',
  }) : super(skill: PlSkill.listening);

  final String before;
  final String after;
  final String gloss;
  final List<String> chips;
  final int correctIndex;
}

class PlSoundImageChallenge extends PlChallenge {
  const PlSoundImageChallenge({
    required super.id,
    required super.tag,
    required super.name,
    required super.xp,
    required super.successTitle,
    required super.successDetail,
    required super.failDetail,
    required this.options,
    required this.correctIndex,
    super.checkLabel = 'Check answer',
  }) : super(skill: PlSkill.listening);

  final List<PlOption> options;
  final int correctIndex;
}

class PlMatchPairsChallenge extends PlChallenge {
  const PlMatchPairsChallenge({
    required super.id,
    required super.tag,
    required super.name,
    required super.xp,
    required super.successTitle,
    required super.successDetail,
    required super.failDetail,
    required this.title,
    required this.subtitle,
    required this.leftHeader,
    required this.rightHeader,
    required this.left,
    required this.right,
    required this.answer,
    required super.skill,
    this.audioLeft = false,
    super.checkLabel = 'Check pairs',
  });

  final String title;
  final String subtitle;
  final String leftHeader;
  final String rightHeader;

  /// Labels of the left column. For audio pairs this is the clip duration.
  final List<String> left;
  final List<String> right;

  /// answer[i] = index in [right] that matches left[i].
  final List<int> answer;
  final bool audioLeft;
}

class PlTranscriptionChallenge extends PlChallenge {
  const PlTranscriptionChallenge({
    required super.id,
    required super.tag,
    required super.name,
    required super.xp,
    required super.successTitle,
    required super.successDetail,
    required super.failDetail,
    required this.expected,
    super.checkLabel = 'Check answer',
  }) : super(skill: PlSkill.listening);

  final String expected;
}

// Reading ----------------------------------------------------------------

class PlHotspotChallenge extends PlChallenge {
  const PlHotspotChallenge({
    required super.id,
    required super.tag,
    required super.name,
    required super.xp,
    required super.successTitle,
    required super.successDetail,
    required super.failDetail,
    required this.clue,
    required this.noteTitle,
    required this.lines,
    required this.correctIndex,
    super.checkLabel = 'Check hotspot',
  }) : super(skill: PlSkill.reading);

  final String clue;
  final String noteTitle;
  final List<String> lines;
  final int correctIndex;
}

class PlClozeChallenge extends PlChallenge {
  const PlClozeChallenge({
    required super.id,
    required super.tag,
    required super.name,
    required super.xp,
    required super.successTitle,
    required super.successDetail,
    required super.failDetail,
    required this.title,
    required this.subtitle,
    required this.segments,
    required this.answers,
    required this.wordBank,
    this.gloss,
    this.bankLabel = 'WORD BANK',
    super.checkLabel = 'Check passage',
    super.skill = PlSkill.reading,
  });

  final String title;
  final String subtitle;

  /// Text between blanks. segments.length == answers.length + 1.
  final List<String> segments;
  final List<String> answers;
  final List<String> wordBank;
  final String? gloss;
  final String bankLabel;
}

class PlTimedSynonymChallenge extends PlChallenge {
  const PlTimedSynonymChallenge({
    required super.id,
    required super.tag,
    required super.name,
    required super.xp,
    required super.successTitle,
    required super.successDetail,
    required super.failDetail,
    required this.passage,
    required this.target,
    required this.options,
    required this.correctIndex,
    super.checkLabel = 'Next word',
  }) : super(skill: PlSkill.reading);

  /// Passage words; words wrapped in * are highlighted chips.
  final String passage;
  final String target;
  final List<String> options;
  final int correctIndex;
}

class PlSentenceOrderChallenge extends PlChallenge {
  const PlSentenceOrderChallenge({
    required super.id,
    required super.tag,
    required super.name,
    required super.xp,
    required super.successTitle,
    required super.successDetail,
    required super.failDetail,
    required this.shuffled,
    required this.correctOrder,
    super.checkLabel = 'Check order',
  }) : super(skill: PlSkill.reading);

  final List<String> shuffled;

  /// correctOrder[i] = index in [shuffled] that belongs at position i.
  final List<int> correctOrder;
}

class PlSpeedReadChallenge extends PlChallenge {
  const PlSpeedReadChallenge({
    required super.id,
    required super.tag,
    required super.name,
    required super.xp,
    required super.successTitle,
    required super.successDetail,
    required super.failDetail,
    required this.passage,
    required this.highlight,
    required this.question,
    required this.options,
    required this.correctIndex,
    super.checkLabel = 'Check answer',
  }) : super(skill: PlSkill.reading);

  final String passage;
  final List<String> highlight;
  final String question;
  final List<String> options;
  final int correctIndex;
}

class PlReadingMcqChallenge extends PlChallenge {
  const PlReadingMcqChallenge({
    required super.id,
    required super.tag,
    required super.name,
    required super.xp,
    required super.successTitle,
    required super.successDetail,
    required super.failDetail,
    required this.message,
    required this.question,
    required this.options,
    required this.correctIndex,
    this.gloss,
    super.checkLabel = 'Check answer',
  }) : super(skill: PlSkill.reading);

  final String message;
  final String? gloss;
  final String question;
  final List<String> options;
  final int correctIndex;
}

// Writing ----------------------------------------------------------------

class PlFreeWriteChallenge extends PlChallenge {
  const PlFreeWriteChallenge({
    required super.id,
    required super.tag,
    required super.name,
    required super.xp,
    required super.successTitle,
    required super.successDetail,
    required super.failDetail,
    required this.title,
    required this.prompt,
    required this.minWords,
    required this.maxWords,
    required this.hint,
    this.sender,
    this.phrases = const <String>[],
    this.checklist = const <String>[],
    this.levelLabel = 'A2',
    super.checkLabel = 'Submit reply',
  }) : super(skill: PlSkill.writing);

  final String title;

  /// Chat message (when [sender] set) or task card text.
  final String prompt;
  final String? sender;
  final int minWords;
  final int maxWords;
  final String hint;
  final List<String> phrases;
  final List<String> checklist;
  final String levelLabel;
}

class PlWordBuildChallenge extends PlChallenge {
  const PlWordBuildChallenge({
    required super.id,
    required super.tag,
    required super.name,
    required super.xp,
    required super.successTitle,
    required super.successDetail,
    required super.failDetail,
    required this.title,
    required this.prompt,
    required this.tiles,
    required this.answer,
    this.fromAudio = false,
    super.checkLabel = 'Check sentence',
  }) : super(skill: PlSkill.writing);

  final String title;
  final String prompt;
  final List<String> tiles;
  final List<String> answer;
  final bool fromAudio;
}

class PlErrorSpotChallenge extends PlChallenge {
  const PlErrorSpotChallenge({
    required super.id,
    required super.tag,
    required super.name,
    required super.xp,
    required super.successTitle,
    required super.successDetail,
    required super.failDetail,
    required this.meaning,
    required this.words,
    required this.wrongIndex,
    required this.correction,
    required this.suggestions,
    super.checkLabel = 'Check correction',
  }) : super(skill: PlSkill.writing);

  final String meaning;
  final List<String> words;
  final int wrongIndex;
  final String correction;
  final List<String> suggestions;
}

class PlRapidRecallChallenge extends PlChallenge {
  const PlRapidRecallChallenge({
    required super.id,
    required super.tag,
    required super.name,
    required super.xp,
    required super.successTitle,
    required super.successDetail,
    required super.failDetail,
    required this.context,
    required this.english,
    required this.accepted,
    required this.helpers,
    super.checkLabel = 'Submit fast',
  }) : super(skill: PlSkill.writing);

  final String context;
  final String english;
  final List<String> accepted;
  final List<String> helpers;
}

// Speaking ---------------------------------------------------------------

enum PlOralLayout { prompt, roleplay, targetWords, question, picture, shadow }

class PlOralChallenge extends PlChallenge {
  const PlOralChallenge({
    required super.id,
    required super.tag,
    required super.name,
    required super.xp,
    required super.successTitle,
    required super.successDetail,
    required super.failDetail,
    required super.checkLabel,
    required this.layout,
    required this.title,
    required this.transcript,
    required this.micTitle,
    required this.micSubtitle,
    this.subtitle,
    this.body,
    this.speaker,
    this.cue,
    this.gloss,
    this.items = const <PlOption>[],
    this.step,
  }) : super(skill: PlSkill.speaking);

  final PlOralLayout layout;
  final String title;
  final String? subtitle;
  final String? body;
  final String? speaker;
  final String? cue;
  final String? gloss;
  final List<PlOption> items;
  final String? step;

  /// What the (simulated) recogniser "hears" once the learner speaks.
  final String transcript;
  final String micTitle;
  final String micSubtitle;
}

// ---------------------------------------------------------------------------
// Session results
// ---------------------------------------------------------------------------

class PlChallengeResult {
  const PlChallengeResult({required this.challenge, required this.correct});

  final PlChallenge challenge;
  final bool correct;
}
