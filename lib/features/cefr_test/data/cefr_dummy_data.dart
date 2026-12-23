import 'package:flutter/material.dart';

import '../cefr_style.dart';
import '../models/cefr_models.dart';

/// Static copy for the CEFR Level Test screens (UI only, no backend).
class CefrDummyData {
  CefrDummyData._();

  static const int trialLimit = 10;
  static const int trialsUsed = 3;

  static const String headerLevel = 'Level Test · CEFR A0–B1';
  static const String questionsHeader = 'CILS A2 · Language Questions';

  // -------------------------------------------------------------------------
  // Plans
  // -------------------------------------------------------------------------

  static const List<CefrPlan> plans = <CefrPlan>[
    CefrPlan(
      id: 'essential',
      name: 'Essential',
      quota: '25 LEVEL TESTS / MO',
      quarterlyQuota: '25 LEVEL TESTS / MO',
      monthlyPrice: 6.99,
      quarterlyMonthlyPrice: 5.24,
      quotaTone: CefrTone.peach,
      features: <CefrPlanFeature>[
        CefrPlanFeature(Icons.translate_rounded, '25 CEFR Checks'),
      ],
    ),
    CefrPlan(
      id: 'pro',
      name: 'Pro Pass',
      quota: 'UNLIMITED LEVEL TESTS',
      quarterlyQuota: 'UNLIMITED LEVEL TESTS',
      monthlyPrice: 12.99,
      quarterlyMonthlyPrice: 9.74,
      bestValue: true,
      features: <CefrPlanFeature>[
        CefrPlanFeature(Icons.all_inclusive_rounded, 'Unlimited Tests'),
      ],
    ),
    CefrPlan(
      id: 'all',
      name: 'All-Access',
      quota: 'CEFR + CILS A2 PREP',
      quarterlyQuota: 'CEFR CILS A1+A2 PREP',
      monthlyPrice: 19.99,
      quarterlyMonthlyPrice: 14.99,
      quotaTone: CefrTone.blue,
      features: <CefrPlanFeature>[
        CefrPlanFeature(Icons.all_inclusive_rounded, 'Unlimited Tests'),
        CefrPlanFeature(Icons.school_rounded, 'Full CILS A2 Mock'),
      ],
    ),
  ];

  // -------------------------------------------------------------------------
  // Speaking
  // -------------------------------------------------------------------------

  static const List<CefrSpeakingPrompt> speaking = <CefrSpeakingPrompt>[
    CefrSpeakingPrompt(
      topic: 'Introductions',
      text: '“Ciao! Come ti chiami e di dove sei?”',
    ),
    CefrSpeakingPrompt(
      topic: 'Daily life',
      text:
          '“Puoi raccontarmi com’è una tua giornata tipica, dalla mattina alla sera?”',
    ),
    CefrSpeakingPrompt(
      topic: 'Food & café',
      text: '“Cosa ordini di solito quando vai al bar la mattina?”',
    ),
    CefrSpeakingPrompt(
      topic: 'Past weekend',
      text: '“Che cosa hai fatto lo scorso fine settimana?”',
    ),
    CefrSpeakingPrompt(
      topic: 'Future plans',
      text: '“Dove ti piacerebbe viaggiare l’anno prossimo, e perché?”',
    ),
  ];

  // -------------------------------------------------------------------------
  // Results
  // -------------------------------------------------------------------------

  static const String resultLevel = 'A2';
  static const String resultName = 'Elementary';
  static const String resultTagline =
      'Ready for everyday Italian conversations.';
  static const String nextFocus = 'Continue in Chapter 3.';

  static const List<CefrSkillResult> skills = <CefrSkillResult>[
    CefrSkillResult(
      name: 'Speaking',
      subtitle: 'Natural everyday cadence',
      icon: Icons.record_voice_over_rounded,
      tone: CefrTone.purple,
      level: 'A2',
      percent: 0.75,
      detailLevel: 'A2 · 5 topics',
      strength: 'Clear present-tense routines and natural greetings.',
      improve: 'Switch more smoothly into past and future timeframes.',
    ),
    CefrSkillResult(
      name: 'Grammar',
      subtitle: 'Present & past tense forms',
      icon: Icons.spellcheck_rounded,
      tone: CefrTone.blue,
      level: 'A1',
      percent: 0.5,
      detailLevel: 'A1 · 3 of 5',
      strength: 'Accurate prepositions and simple word order.',
      improve: 'Auxiliary verbs and agreement in passato prossimo.',
    ),
    CefrSkillResult(
      name: 'Vocabulary',
      subtitle: 'Travel, café & daily lexicon',
      icon: Icons.menu_book_rounded,
      tone: CefrTone.yellow,
      level: 'A2',
      percent: 0.8,
      detailLevel: 'A2 · 4 of 5',
      strength: 'Strong grasp of everyday, café, and travel terms.',
      improve: 'Expand connectors for expressing personal opinions.',
    ),
  ];

  static const List<CefrScoreWeight> weights = <CefrScoreWeight>[
    CefrScoreWeight(
      Icons.record_voice_over_rounded,
      'Speaking & Fluency',
      '40%',
      CefrTone.red,
    ),
    CefrScoreWeight(
      Icons.menu_book_rounded,
      'Vocabulary & Lexicon',
      '35%',
      CefrTone.green,
    ),
    CefrScoreWeight(
      Icons.spellcheck_rounded,
      'Grammar & Structure',
      '25%',
      CefrTone.green,
    ),
  ];

  // -------------------------------------------------------------------------
  // 30 language questions
  // -------------------------------------------------------------------------

  static const List<CefrQuestion> questions = <CefrQuestion>[
    // Q01
    CefrChoiceQuestion(
      typeLabel: 'MULTIPLE CHOICE',
      category: 'Grammar & syntax',
      categoryTone: CefrTone.blue,
      footer: 'Select an answer to continue.',
      layout: CefrOptionLayout.lettered,
      stem: CefrSentenceStem(
        'Domani mattina ___ il treno per Firenze alle 8:15.',
        caption: 'Choose the single option that best completes the sentence.',
      ),
      options: <CefrOption>[
        CefrOption('prenderò'),
        CefrOption('ho preso'),
        CefrOption('prendevo'),
        CefrOption('prendere'),
      ],
    ),
    // Q02
    CefrFillBlanksQuestion(
      typeLabel: 'FILL IN THE BLANKS',
      category: 'Vocabulary & forms',
      categoryTone: CefrTone.yellow,
      footer: 'Fill both blanks to continue.',
      sentence:
          'Per arrivare in centro, devi ___ l’autobus 14 e ___ alla terza fermata.',
      caption:
          'Tap a word below to fill the active blank, or tap a filled blank to clear it.',
      bank: <String>['prendere', 'scendere', 'guidare', 'partire'],
    ),
    // Q03
    CefrTileBuildQuestion(
      typeLabel: 'SENTENCE UNSCRAMBLING',
      category: 'Word order',
      categoryTone: CefrTone.blue,
      footer: 'Place all 5 tiles to continue.',
      prompt: 'Arrange the words into a natural Italian sentence:',
      subtitle: '“On Sundays I always have breakfast at the bar.”',
      placeholder: 'Tap words below to build the sentence…',
      tiles: <String>['al bar', 'faccio', 'La domenica', 'sempre', 'colazione'],
    ),
    // Q04
    CefrRankQuestion(
      typeLabel: 'DIRECTIONAL RANKING',
      category: 'Frequency & nuance',
      categoryTone: CefrTone.purple,
      footer: 'Adjust the order to continue.',
      prompt: 'Rank from least frequent (top) to most frequent (bottom):',
      caption: 'Use the arrows to reorder the Italian frequency adverbs.',
      topLabel: '0% · NEVER',
      bottomLabel: '100% · ALWAYS',
      items: <String>['spesso', 'mai', 'sempre', 'qualche volta'],
    ),
    // Q05
    CefrCategorizeQuestion(
      typeLabel: 'GROUPED CATEGORIZATION',
      category: 'Noun gender',
      categoryTone: CefrTone.blue,
      footer: 'Categorize all 4 words to continue.',
      prompt: 'Sort each Italian noun into its correct grammatical group:',
      caption: 'Select a bucket, then tap words to place them.',
      buckets: <String>['Maschile (il / lo)', 'Femminile (la)'],
      words: <String>['problema', 'stazione', 'giorno', 'notte'],
    ),
    // Q06
    CefrMatchQuestion(
      typeLabel: 'MATCHING MATRICES',
      category: 'Functional phrases',
      categoryTone: CefrTone.yellow,
      footer: 'Match all 4 pairs to continue.',
      prompt: 'Match each Italian phrase with its English meaning:',
      left: <String>[
        'Quanto costa?',
        'Mi scusi',
        'Il conto, per favore',
        'Dov’è l’uscita?',
      ],
      right: <String>[
        'The bill, please',
        'How much is it?',
        'Where is the exit?',
        'Excuse me',
      ],
    ),
    // Q07
    CefrErrorSpotQuestion(
      typeLabel: 'ERROR SPOTTING',
      category: 'Proofreading',
      categoryTone: CefrTone.red,
      footer: 'Tap a segment to continue.',
      prompt: 'Tap the segment that contains a grammar error:',
      segments: <String>[
        'Ieri pomeriggio',
        'Maria ha telefonato',
        'al suo amico',
        'e lo ha invitato',
        'di venire a cena.',
      ],
      caption:
          'One highlighted phrase uses an incorrect preposition or verb form.',
    ),
    // Q08
    CefrChoiceQuestion(
      typeLabel: 'SYNONYM MATCHING',
      category: 'Lexical range',
      categoryTone: CefrTone.yellow,
      footer: 'Select a synonym to continue.',
      layout: CefrOptionLayout.grid,
      stem: CefrTargetStem(
        prompt: 'Select the closest Italian synonym for:',
        word: 'cominciare',
        example: '“La lezione sta per cominciare.”',
      ),
      options: <CefrOption>[
        CefrOption('iniziare'),
        CefrOption('finire'),
        CefrOption('aspettare'),
        CefrOption('dimenticare'),
      ],
    ),
    // Q09
    CefrChoiceQuestion(
      typeLabel: 'WORD ASSOCIATION CHAIN',
      category: 'Semantic bridge',
      categoryTone: CefrTone.yellow,
      footer: 'Select the missing link to continue.',
      layout: CefrOptionLayout.grid,
      stem: CefrChainStem(
        prompt: 'Complete the semantic chain:',
        chain: <String?>['stazione', 'biglietto', null, 'partenza'],
      ),
      options: <CefrOption>[
        CefrOption('binario'),
        CefrOption('forchetta'),
        CefrOption('cuscino'),
        CefrOption('quaderno'),
      ],
    ),
    // Q10
    CefrAffixQuestion(
      typeLabel: 'PREFIX–SUFFIX BLOCKS',
      category: 'Word formation',
      categoryTone: CefrTone.purple,
      footer: 'Choose both a prefix and a suffix.',
      prompt: 'Build the Italian adverb meaning “unhappily”:',
      root: 'felice',
      prefixes: <String>['in-', 'ri-', 'dis-'],
      suffixes: <String>['-mente', '-zione', '-oso'],
    ),
    // Q11
    CefrTileBuildQuestion(
      typeLabel: 'SCRAMBLED DEFINITION',
      category: 'Dictionary skills',
      categoryTone: CefrTone.yellow,
      footer: 'Place all 4 chunks to continue.',
      prompt: 'Unscramble the Italian definition of this word:',
      target: 'la farmacia',
      placeholder: 'Tap chunks below to assemble the definition…',
      tiles: <String>['le medicine', 'Negozio', 'si vendono', 'dove'],
    ),
    // Q12
    CefrChoiceQuestion(
      typeLabel: 'ROOT WORD ANALYSIS',
      category: 'Morphology',
      categoryTone: CefrTone.purple,
      footer: 'Select a morpheme and its meaning.',
      stem: CefrMorphemeStem(
        prompt: 'Tap the core root morpheme, then choose its meaning:',
        morphemes: <String>['ri-', 'scriv', '-ere'],
      ),
      options: <CefrOption>[
        CefrOption('to write (scrivere)'),
        CefrOption('to read (leggere)'),
        CefrOption('to repeat (ripetere)'),
      ],
    ),
    // Q13
    CefrGridRowsQuestion(
      typeLabel: 'SENTENCE COMPLETION GRID',
      category: 'Grid completion',
      categoryTone: CefrTone.blue,
      footer: 'Complete all 3 rows to continue.',
      prompt: 'Tap each row’s missing word to complete the grid:',
      numbered: true,
      rows: <CefrGridRow>[
        CefrGridRow('Dove ___ stasera?', <String>['vai', 'vado', 'andate']),
        CefrGridRow('Noi ___ una pizza.', <String>[
          'mangiamo',
          'mangia',
          'mangi',
        ]),
        CefrGridRow('Loro ___ alle nove.', <String>[
          'partono',
          'parte',
          'partiamo',
        ]),
      ],
    ),
    // Q14
    CefrConjugationQuestion(
      typeLabel: 'CONJUGATION LADDER',
      category: 'Verb conjugation',
      categoryTone: CefrTone.blue,
      footer: 'Select both missing forms to continue.',
      verb: 'andare',
      tense: '(presente)',
      caption: 'Fill the 2 missing rungs',
      rows: <CefrConjugationRow>[
        CefrConjugationRow('io', form: 'vado'),
        CefrConjugationRow('tu', form: 'vai'),
        CefrConjugationRow('lui / lei', choices: <String>['va', 'anda']),
        CefrConjugationRow('noi', form: 'andiamo'),
        CefrConjugationRow('voi', form: 'andate'),
        CefrConjugationRow('loro', choices: <String>['vanno', 'andano']),
      ],
    ),
    // Q15
    CefrFillBlanksQuestion(
      typeLabel: 'CLOZE PASSAGE',
      category: 'Contextual cloze',
      categoryTone: CefrTone.blue,
      footer: 'Fill all 3 gaps to continue.',
      numbered: true,
      sentence:
          'Ciao Giulia, sabato prossimo ___ una festa a casa mia. Se vuoi, ___ portare un dolce. Ti aspetto ___ otto!',
      caption: 'Tap a numbered gap, then pick the matching word.',
      bank: <String>['organizzo', 'puoi', 'alle', 'nelle'],
    ),
    // Q16
    CefrTileBuildQuestion(
      typeLabel: 'IDIOM RECONSTRUCTION',
      category: 'Idiomatic Italian',
      categoryTone: CefrTone.yellow,
      footer: 'Place all 4 words to continue.',
      prompt: 'Reconstruct the Italian expression meaning “Good luck!”:',
      hint: 'Literal hint: “Into the mouth of the wolf”',
      placeholder: 'Tap words to build the idiom…',
      tiles: <String>['lupo', 'In', 'al', 'bocca'],
    ),
    // Q17
    CefrSkeletonQuestion(
      typeLabel: 'STRUCTURAL SKELETON',
      category: 'Syntax frame',
      categoryTone: CefrTone.blue,
      footer: 'Select auxiliary and participle.',
      prompt: 'Complete the past tense skeleton for “She arrived early”:',
      slots: <CefrSkeletonSlot>[
        CefrSkeletonSlot('SOGGETTO', fixed: 'Lei'),
        CefrSkeletonSlot('AUSILIARE'),
        CefrSkeletonSlot('PARTICIPIO'),
      ],
      options: <(String, int)>[
        ('è', 1),
        ('ha', 1),
        ('arrivata', 2),
        ('arrivato', 2),
      ],
    ),
    // Q18
    CefrChoiceQuestion(
      typeLabel: 'FALSE COGNATE',
      category: 'False friends',
      categoryTone: CefrTone.red,
      footer: 'Select the true meaning to continue.',
      stem: CefrCognateStem(
        before: '“',
        word: 'Attualmente',
        after: ' lavoro in un ufficio a Milano.”',
        question: 'What does attualmente mean in this Italian sentence?',
      ),
      options: <CefrOption>[
        CefrOption('Currently / At the moment'),
        CefrOption('Actually / In fact'),
        CefrOption('Eventually / Later on'),
      ],
    ),
    // Q19
    CefrMatchQuestion(
      typeLabel: 'PREFIX–ROOT MATCHING',
      category: 'Morphology',
      categoryTone: CefrTone.purple,
      footer: 'Match all 4 pairs to continue.',
      prompt: 'Pair each prefix with its valid Italian root:',
      centerLeft: true,
      left: <String>['ri-', 'in-', 's-', 'dis-'],
      right: <String>['utile', 'ordine', 'fare', 'contento'],
    ),
    // Q20
    CefrGridRowsQuestion(
      typeLabel: 'PREPOSITION GAP FILLS',
      category: 'Prepositions',
      categoryTone: CefrTone.blue,
      footer: 'Pick all 3 prepositions to continue.',
      prompt: 'Choose the right preposition for each phrase:',
      inline: true,
      rows: <CefrGridRow>[
        CefrGridRow('Vado ___ Roma', <String>['a', 'in', 'da']),
        CefrGridRow('Abito ___ Italia', <String>['a', 'in', 'su']),
        CefrGridRow('Vengo ___ Marco', <String>['da', 'in', 'a']),
      ],
    ),
    // Q21
    CefrChoiceQuestion(
      typeLabel: 'REGISTER IDENTIFICATION',
      category: 'Pragmatics',
      categoryTone: CefrTone.purple,
      footer: 'Select a register to continue.',
      stem: CefrQuoteStem(
        quote:
            '“Gentile Signora Bianchi, Le scrivo per confermare il nostro appuntamento di giovedì.”',
        caption: 'Identify the social register of this message.',
      ),
      options: <CefrOption>[
        CefrOption('Formale (Lei)', sub: 'Professional / respectful'),
        CefrOption('Informale (Tu)', sub: 'Friends & family'),
        CefrOption('Colloquiale / Slang', sub: 'Casual spoken'),
      ],
    ),
    // Q22
    CefrMatchQuestion(
      typeLabel: 'COLLOCATION PAIRING',
      category: 'Natural collocations',
      categoryTone: CefrTone.yellow,
      footer: 'Match all 3 collocations to continue.',
      prompt: 'Pair each Italian verb with its natural noun partner:',
      left: <String>['prendere', 'fare', 'avere'],
      right: <String>['fretta', 'un caffè', 'una passeggiata'],
    ),
    // Q23
    CefrChoiceQuestion(
      typeLabel: 'RELATIVE PRONOUN',
      category: 'Clause linking',
      categoryTone: CefrTone.blue,
      footer: 'Select a relative pronoun to continue.',
      layout: CefrOptionLayout.grid,
      stem: CefrSentenceStem(
        'La città ___ sono nato si chiama Bologna.',
        caption:
            'Insert the relative pronoun that links the place to the clause.',
      ),
      options: <CefrOption>[
        CefrOption('dove'),
        CefrOption('che'),
        CefrOption('chi'),
        CefrOption('cui'),
      ],
    ),
    // Q24
    CefrSegmentQuestion(
      typeLabel: 'BOUNDARY SEGMENTATION',
      category: 'Word boundaries',
      categoryTone: CefrTone.yellow,
      footer: 'Insert word breaks to continue.',
      prompt:
          'Tap between segments to split this continuous phrase into words:',
      segments: <String>['vorrei', 'un', 'biglietto', 'di', 'solo', 'andata'],
      caption: 'Tap the dots between segments to toggle a word boundary.',
    ),
    // Q25
    CefrWriteQuestion(
      typeLabel: 'SUMMARIZATION',
      category: 'Concise synthesis',
      categoryTone: CefrTone.blue,
      footer: 'Write 2 to 8 words to continue.',
      mode: CefrWriteMode.summary,
      source:
          '“Avviso: La biblioteca comunale resterà chiusa venerdì 15 maggio per lavori di manutenzione.”',
      sourceLabel: 'YOUR ITALIAN SUMMARY',
      placeholder: 'Scrivi un breve riassunto…',
    ),
    // Q26
    CefrChoiceQuestion(
      typeLabel: 'MODAL VERB PRECISION',
      category: 'Modal verbs',
      categoryTone: CefrTone.blue,
      footer: 'Choose a modal verb to continue.',
      stem: CefrSentenceStem(
        'Ho finito i soldi: ___ andare in banca subito.',
        caption: 'Select the modal verb expressing necessity/obligation.',
      ),
      options: <CefrOption>[
        CefrOption('devo', sub: 'Obligation (dovere)'),
        CefrOption('posso', sub: 'Ability / Permission (potere)'),
        CefrOption('voglio', sub: 'Desire (volere)'),
      ],
    ),
    // Q27
    CefrChoiceQuestion(
      typeLabel: 'COMPARATIVE ANALYSIS',
      category: 'Comparatives',
      categoryTone: CefrTone.blue,
      footer: 'Select a comparison to continue.',
      stem: CefrCompareStem(
        left: 'TRENO',
        leftValue: '1h 10m',
        right: 'AUTOBUS',
        rightValue: '2h 30m',
        sentence: 'Il treno è ___ l’autobus.',
      ),
      options: <CefrOption>[
        CefrOption('più veloce di'),
        CefrOption('meno veloce di'),
        CefrOption('veloce quanto'),
      ],
    ),
    // Q28
    CefrSynAntQuestion(
      typeLabel: 'SYNONYM–ANTONYM MATRIX',
      category: 'Lexical matrix',
      categoryTone: CefrTone.yellow,
      footer: 'Select one from each column.',
      word: 'facile',
      caption: 'Pick 1 synonym & 1 antonym',
      synonyms: <String>['semplice', 'caro', 'lento'],
      antonyms: <String>['difficile', 'leggero', 'chiaro'],
    ),
    // Q29
    CefrChoiceQuestion(
      typeLabel: 'DISCOURSE MARKER',
      category: 'Cohesion',
      categoryTone: CefrTone.purple,
      footer: 'Select a discourse marker to continue.',
      layout: CefrOptionLayout.grid,
      stem: CefrSentenceStem(
        'Piove molto forte oggi; ___ prendo l’ombrello.',
        caption: 'Insert the connector that expresses cause and result.',
      ),
      options: <CefrOption>[
        CefrOption('quindi'),
        CefrOption('però'),
        CefrOption('inoltre'),
        CefrOption('invece'),
      ],
    ),
    // Q30
    CefrWriteQuestion(
      typeLabel: 'SENTENCE TRANSFORMATION',
      category: 'Transformation',
      categoryTone: CefrTone.blue,
      footer: 'Type the formal sentence to finish.',
      mode: CefrWriteMode.transform,
      source: '“Scusa, puoi ripetere il tuo numero?”',
      sourceLabel: 'ORIGINAL (INFORMALE · TU)',
      transformLabel: 'TRANSFORM TO FORMALE (LEI)',
      placeholder: 'Mi scusi, può…',
      minWords: 3,
      maxWords: 40,
    ),
  ];
}
