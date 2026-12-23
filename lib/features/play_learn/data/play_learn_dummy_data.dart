import 'package:flutter/material.dart';

import '../models/play_learn_models.dart';

/// Static demo content for the Play & Learn design. Nothing here talks to the
/// backend: it mirrors the copy used in the Figma frames so the screens can be
/// reviewed end to end.
class PlayLearnDummyData {
  PlayLearnDummyData._();

  static const int streak = 12;
  static const int startingXp = 240;

  static const String activeMilestoneCategory = 'MILESTONE 4 · TRANSIT';
  static const String activeMilestoneTitle =
      'Buy train tickets & ask platform info';
  static const String activeMilestoneShortTitle = 'Buy train tickets & info';

  static const List<PlRegion> regions = <PlRegion>[
    PlRegion(
      index: 1,
      category: 'REGION 1 · DINING',
      title: 'Al Bar & Tavola',
      icon: Icons.restaurant_rounded,
      state: PlRegionState.done,
      badge: '2 / 3 Done',
      aheadLabel: 'NEXT STOP · TRANSIT',
      milestones: <PlMilestone>[
        PlMilestone(
          number: 1,
          title: 'Café & Chat',
          icon: Icons.local_cafe_rounded,
          status: PlNodeStatus.done,
        ),
        PlMilestone(
          number: 2,
          title: 'Trattoria Menu',
          icon: Icons.menu_book_rounded,
          status: PlNodeStatus.done,
          alignRight: true,
        ),
        PlMilestone(
          number: 3,
          title: 'Skipped',
          icon: Icons.chair_rounded,
          status: PlNodeStatus.skipped,
        ),
      ],
    ),
    PlRegion(
      index: 2,
      category: 'REGION 2 · TRANSIT',
      title: 'In Stazione & Via',
      icon: Icons.directions_transit_rounded,
      state: PlRegionState.active,
      badge: 'Active',
      aheadLabel: 'AHEAD · LOCAL CULTURE',
      milestones: <PlMilestone>[
        PlMilestone(
          number: 4,
          title: 'Train Tickets',
          icon: Icons.confirmation_number_rounded,
          status: PlNodeStatus.active,
          progress: 0.5,
        ),
        PlMilestone(
          number: 5,
          title: 'City Buses',
          icon: Icons.directions_bus_rounded,
          status: PlNodeStatus.locked,
        ),
        PlMilestone(
          number: 6,
          title: 'Ferry Dock',
          icon: Icons.directions_boat_rounded,
          status: PlNodeStatus.locked,
          alignRight: true,
        ),
      ],
    ),
    PlRegion(
      index: 3,
      category: 'REGION 3 · LOCAL CULTURE',
      title: 'In Piazza & Quartiere',
      icon: Icons.storefront_rounded,
      state: PlRegionState.upcoming,
      badge: 'Upcoming',
      aheadLabel: 'AHEAD · COASTAL TRAVEL',
      milestones: <PlMilestone>[
        PlMilestone(
          number: 7,
          title: 'Morning Market',
          icon: Icons.shopping_basket_rounded,
          status: PlNodeStatus.locked,
        ),
        PlMilestone(
          number: 8,
          title: 'Neighbors',
          icon: Icons.groups_rounded,
          status: PlNodeStatus.locked,
          alignRight: true,
        ),
      ],
    ),
    PlRegion(
      index: 4,
      category: 'REGION 4 · COASTAL TRAVEL',
      title: 'Costiera & Mare',
      icon: Icons.beach_access_rounded,
      state: PlRegionState.upcoming,
      badge: 'Upcoming',
      aheadLabel: 'AHEAD · ARTS & HERITAGE',
      milestones: <PlMilestone>[
        PlMilestone(
          number: 9,
          title: 'Beach & Lido',
          icon: Icons.beach_access_rounded,
          status: PlNodeStatus.locked,
        ),
        PlMilestone(
          number: 10,
          title: 'Boat Tour',
          icon: Icons.sailing_rounded,
          status: PlNodeStatus.locked,
          alignRight: true,
        ),
        PlMilestone(
          number: 11,
          title: 'Seaside Hotel',
          icon: Icons.hotel_rounded,
          status: PlNodeStatus.locked,
        ),
      ],
    ),
    PlRegion(
      index: 5,
      category: 'REGION 5 · ARTS & HERITAGE',
      title: 'Arte, Musei & Eventi',
      icon: Icons.museum_rounded,
      state: PlRegionState.upcoming,
      badge: 'Upcoming',
      milestones: <PlMilestone>[
        PlMilestone(
          number: 12,
          title: 'Museum Tour',
          icon: Icons.account_balance_rounded,
          status: PlNodeStatus.locked,
        ),
        PlMilestone(
          number: 13,
          title: 'Live Concert',
          icon: Icons.music_note_rounded,
          status: PlNodeStatus.locked,
          alignRight: true,
        ),
        PlMilestone(
          number: 14,
          title: 'Festa Finale',
          icon: Icons.emoji_events_rounded,
          status: PlNodeStatus.locked,
          isFinale: true,
        ),
      ],
    ),
  ];

  // -------------------------------------------------------------------------
  // Listening
  // -------------------------------------------------------------------------

  static const List<PlChallenge> listening = <PlChallenge>[
    PlAudioMcqChallenge(
      id: 'listen-al-bar',
      tag: 'LISTENING · AL BAR',
      name: 'Al Bar Dialogue',
      xp: 20,
      duration: '0:18',
      question: 'Cosa ordina Marco per colazione?',
      questionGloss: 'What does Marco order for breakfast?',
      options: <PlOption>[
        PlOption('Un cappuccino e un cornetto alla crema'),
        PlOption('Un caffè macchiato e un panino'),
        PlOption('Un tè caldo e due biscotti'),
        PlOption("Un succo d'arancia e una brioche"),
      ],
      correctIndex: 0,
      successTitle: 'Excellent!',
      successDetail: 'Meaning: "A cappuccino and a cream croissant, please."',
      failDetail: 'Correct answer: "Un cappuccino e un cornetto alla crema"',
    ),
    PlListenFillChallenge(
      id: 'listen-fill',
      tag: 'LISTENING · FILL IN THE BLANK',
      name: 'Fill-in-the-Blank',
      xp: 25,
      before: '“Vorrei un',
      after: 'macchiato, per favore.”',
      gloss: 'I would like a macchiato coffee, please',
      chips: <String>['caffè', 'cornetto', 'succo', 'tè'],
      correctIndex: 0,
      successTitle: 'Great ear!',
      successDetail: 'Meaning: "I would like a macchiato coffee, please."',
      failDetail: 'Correct answer: "caffè" — Vorrei un caffè macchiato.',
    ),
    PlMatchPairsChallenge(
      id: 'listen-pairs',
      skill: PlSkill.listening,
      tag: 'LISTENING · MATCHING PAIRS',
      name: 'Matching Pairs',
      xp: 25,
      title: 'Match each audio to its text',
      subtitle:
          'Tap an audio clip on the left, then its Italian match on the right.',
      leftHeader: 'AUDIO',
      rightHeader: 'ITALIAN TEXT',
      audioLeft: true,
      left: <String>['0:02', '0:02', '0:03', '0:02'],
      right: <String>['la stazione', 'il conto', 'il cappuccino', 'la piazza'],
      answer: <int>[0, 1, 2, 3],
      successTitle: 'Spot on!',
      successDetail: 'All 4 audio clips matched accurately on the first round.',
      failDetail: 'Clip 1 says “il cappuccino” rather than “la stazione”.',
    ),
    PlTranscriptionChallenge(
      id: 'listen-transcription',
      tag: 'LISTENING · TRANSCRIPTION',
      name: 'Transcription',
      xp: 30,
      expected: 'A che ora parte il treno per Roma?',
      successTitle: 'Nicely done!',
      successDetail: 'Meaning: "What time does the train to Rome leave?"',
      failDetail: 'Correct answer: "A che ora parte il treno per Roma?"',
    ),
    PlAudioMcqChallenge(
      id: 'listen-speed',
      tag: 'SPEED CONTROL · DIALOGUE',
      name: 'Speed Control',
      xp: 20,
      duration: '0:36',
      withSpeedToggle: true,
      question: 'Dove va Marco dopo pranzo?',
      questionGloss: 'Switch between 0.5× and 1.0× to catch every word.',
      options: <PlOption>[
        PlOption('Al supermercato'),
        PlOption('In biblioteca'),
        PlOption('Alla stazione'),
      ],
      correctIndex: 1,
      successTitle: 'Sharp listening!',
      successDetail: 'Meaning: "He goes to the library after lunch."',
      failDetail: 'Correct answer: "In biblioteca"',
    ),
    PlSoundImageChallenge(
      id: 'listen-sound-image',
      tag: 'SOUND · IMAGE MATCH',
      name: 'Sound-Image',
      xp: 25,
      options: <PlOption>[
        PlOption('Al bar', subtitle: 'Café', icon: Icons.local_cafe_rounded),
        PlOption(
          'In pizzeria',
          subtitle: 'Pizzeria',
          icon: Icons.local_pizza_rounded,
        ),
        PlOption(
          'Alla stazione',
          subtitle: 'Station',
          icon: Icons.train_rounded,
        ),
        PlOption(
          'In libreria',
          subtitle: 'Bookshop',
          icon: Icons.local_library_rounded,
        ),
      ],
      correctIndex: 0,
      successTitle: 'You got it!',
      successDetail: 'The clip described ordering at the café counter.',
      failDetail: 'Correct answer: "Al bar" — you heard a barista and cups.',
    ),
    PlSentenceMatchChallenge(
      id: 'listen-sentence-match',
      tag: 'LISTENING · SENTENCE MATCH',
      name: 'Sentence Match',
      xp: 25,
      sentences: <String>[
        '“Vorrei prenotare un tavolo per due.”',
        '“A che ora parte il treno per Roma?”',
        '“Mi scusi, quanto costa questo libro?”',
      ],
      correctIndex: 0,
      successTitle: 'Perfect match!',
      successDetail: 'Meaning: "I would like to book a table for two."',
      failDetail: 'Correct answer: "Vorrei prenotare un tavolo per due."',
    ),
  ];

  // -------------------------------------------------------------------------
  // Reading
  // -------------------------------------------------------------------------

  static const List<PlChallenge> reading = <PlChallenge>[
    PlReadingMcqChallenge(
      id: 'read-messaggio',
      tag: 'READING · MESSAGGIO',
      name: 'Message from Giulia',
      xp: 25,
      message:
          '“Ciao Giulia! Passo in pasticceria prima di andare in ufficio. Vuoi il solito cornetto al pistacchio o preferisci qualcosa di salato? Ti aspetto alle nove davanti alla stazione.”',
      gloss:
          '“Hi Giulia! I\'m stopping at the pastry shop before going to the office. Do you want the usual pistachio croissant or something savoury? I\'ll wait for you at nine in front of the station.”',
      question: 'Where will they meet at nine?',
      options: <String>[
        'At the pastry shop',
        'In front of the station',
        'At the office',
      ],
      correctIndex: 1,
      successTitle: 'Well read!',
      successDetail: '“Davanti alla stazione” means “in front of the station”.',
      failDetail:
          'Correct answer: “In front of the station” (davanti alla stazione).',
    ),
    PlHotspotChallenge(
      id: 'read-hotspot',
      tag: 'READING · HOTSPOT',
      name: 'Hotspot',
      xp: 30,
      clue: 'Tap where Luca says when he arrives',
      noteTitle: 'Messaggio da Luca',
      lines: <String>[
        '“Ciao Sofia! Oggi vado a Firenze per lavoro.”',
        '“Prendo il treno regionale delle dieci e venti.”',
        '“Arrivo in piazza verso le undici e mezza.”',
        '“Se piove, ci vediamo dentro al bar!”',
      ],
      correctIndex: 2,
      successTitle: 'Found it!',
      successDetail:
          '“Arrivo… verso le undici e mezza” = “I arrive around 11:30”.',
      failDetail:
          'Correct zone: C — “Arrivo in piazza verso le undici e mezza.”',
    ),
    PlClozeChallenge(
      id: 'read-cloze',
      tag: 'READING · CLOZE',
      name: 'Cloze',
      xp: 30,
      title: 'Fill the missing words',
      subtitle:
          'Select a blank, then tap a word below to complete the passage.',
      segments: <String>[
        'Prima di salire sul ',
        ', Marco controlla il ',
        ' sul tabellone e cerca il suo ',
        '.',
      ],
      answers: <String>['treno', 'binario', 'posto'],
      wordBank: <String>['binario', 'posto', 'treno', 'orario', 'biglietto'],
      successTitle: 'Passage complete!',
      successDetail: 'treno · binario · posto — all three blanks are right.',
      failDetail: 'Correct words: treno, binario, posto.',
    ),
    PlTimedSynonymChallenge(
      id: 'read-synonyms',
      tag: 'READING · TIMED SYNONYMS',
      name: 'Timed Synonyms',
      xp: 30,
      passage:
          '“Ciao Giulia! Passo al *solito* bar per un caffè *veloce*. Prendo un cornetto *caldo* e sono subito *contento*!”',
      target: 'veloce',
      options: <String>['rapido', 'lento', 'freddo', 'chiuso'],
      correctIndex: 0,
      successTitle: 'Quick thinking!',
      successDetail: '“Veloce” and “rapido” both mean “fast”.',
      failDetail: 'Correct synonym: “rapido”.',
    ),
    PlMatchPairsChallenge(
      id: 'read-phrase-match',
      skill: PlSkill.reading,
      tag: 'READING · PHRASE MATCH',
      name: 'Phrase Matching',
      xp: 25,
      title: 'Match the Italian idioms',
      subtitle: 'Tap an Italian fragment, then connect its English meaning.',
      leftHeader: 'ITALIANO',
      rightHeader: 'ENGLISH',
      left: <String>[
        'In bocca al lupo',
        'Costare un occhio',
        'Avere le mani in pasta',
        "Non vedere l'ora",
      ],
      right: <String>[
        'To look forward to',
        'Good luck!',
        'Finger in every pie',
        'Cost an arm and a leg',
      ],
      answer: <int>[1, 3, 2, 0],
      successTitle: 'Idiom master!',
      successDetail: 'All 4 idioms paired with their English meaning.',
      failDetail: '“Costare un occhio” = “Cost an arm and a leg”.',
    ),
    PlSentenceOrderChallenge(
      id: 'read-jumble',
      tag: 'READING · SENTENCE JUMBLE',
      name: 'Sentence Jumble',
      xp: 30,
      shuffled: <String>[
        'Poi ordina un cappuccino e un cornetto caldo.',
        'Alle otto Marco esce di casa e va al bar.',
        "Alla fine saluta il barista e prende l'autobus.",
        'Mentre beve, legge le notizie sul telefono.',
      ],
      correctOrder: <int>[1, 0, 3, 2],
      successTitle: 'Story in order!',
      successDetail:
          'Marco leaves home, orders, reads the news, then takes the bus.',
      failDetail:
          'Start with “Alle otto Marco esce di casa…”, then order, read, leave.',
    ),
    PlSpeedReadChallenge(
      id: 'read-speed',
      tag: 'READING · TIMED PASSAGE',
      name: 'Speed Ticker',
      xp: 30,
      passage:
          'Attenzione passeggeri: il treno Frecciarossa per Milano partirà alle ore otto e quarantacinque dal binario tre invece che dal binario uno.',
      highlight: <String>['Frecciarossa', 'ore otto e quarantacinque'],
      question: 'When does the train to Milan depart?',
      options: <String>[
        '08:15 · Platform 1',
        '08:45 · Platform 3',
        '09:45 · Platform 3',
      ],
      correctIndex: 1,
      successTitle: 'Speedy reader!',
      successDetail: '“Otto e quarantacinque” = 08:45, from platform three.',
      failDetail: 'Correct answer: 08:45 · Platform 3.',
    ),
  ];

  // -------------------------------------------------------------------------
  // Writing
  // -------------------------------------------------------------------------

  static const List<PlChallenge> writing = <PlChallenge>[
    PlFreeWriteChallenge(
      id: 'write-quick-reply',
      tag: 'WRITING · QUICK REPLY',
      name: 'Quick Reply',
      xp: 30,
      title: 'Reply to Luca’s message',
      sender: 'Luca',
      prompt:
          '“Stasera facciamo una pizza alle otto? Dimmi se puoi venire e a che ora arrivi.”',
      hint: 'Say if you can join tonight and what time you’ll arrive.',
      minWords: 15,
      maxWords: 35,
      phrases: <String>[
        'Volentieri!',
        'Arrivo verso le otto',
        'Ci vediamo lì!',
      ],
      successTitle: 'Great reply!',
      successDetail:
          'Clear answer with a time — Luca knows when to expect you.',
      failDetail: 'Write at least 15 words and mention when you’ll arrive.',
    ),
    PlWordBuildChallenge(
      id: 'write-dictation',
      tag: '1 / 6 · DICTATION',
      name: 'Dictation',
      xp: 20,
      fromAudio: true,
      title: 'Build what you hear',
      prompt: 'Luca · Voice Note',
      tiles: <String>[
        'cornetto,',
        'favore.',
        'un',
        'tè',
        'e',
        'grazie.',
        'per',
        'Un',
        'caffè',
      ],
      answer: <String>['Un', 'caffè', 'e', 'un', 'cornetto,', 'per', 'favore.'],
      checkLabel: 'Check dictation',
      successTitle: 'Perfect dictation!',
      successDetail: '“Un caffè e un cornetto, per favore.”',
      failDetail: 'Correct: “Un caffè e un cornetto, per favore.”',
    ),
    PlErrorSpotChallenge(
      id: 'write-error-spot',
      tag: '2 / 6 · ERROR SPOTTING',
      name: 'Error Spotting',
      xp: 20,
      meaning: 'Meaning: “Tonight we are eating a pizza at eight.”',
      words: <String>['Stasera', 'mangiamo', 'un', 'pizza', 'alle', 'otto.'],
      wrongIndex: 2,
      correction: 'una',
      suggestions: <String>['una', 'il', 'gli'],
      successTitle: 'Sharp eye!',
      successDetail: '“Pizza” is feminine, so it takes “una”.',
      failDetail: 'Gender agreement: “un” → “una” pizza.',
    ),
    PlWordBuildChallenge(
      id: 'write-reconstruction',
      tag: '3 / 6 · RECONSTRUCTION',
      name: 'Sentence Reconstruction',
      xp: 25,
      title: 'Build the Italian sentence',
      prompt: '“Can we book a table for two at eight?”',
      tiles: <String>[
        'tavolo',
        'per',
        'un',
        'due',
        'alle',
        'otto?',
        'Possiamo',
        'prenotare',
        'tre',
      ],
      answer: <String>[
        'Possiamo',
        'prenotare',
        'un',
        'tavolo',
        'per',
        'due',
        'alle',
        'otto?',
      ],
      successTitle: 'Well built!',
      successDetail: '“Possiamo prenotare un tavolo per due alle otto?”',
      failDetail: 'Correct: “Possiamo prenotare un tavolo per due alle otto?”',
    ),
    PlRapidRecallChallenge(
      id: 'write-rapid',
      tag: '4 / 6 · RAPID RECALL',
      name: 'Rapid Recall',
      xp: 25,
      context: 'AT THE TRATTORIA',
      english: '“The check, please!”',
      accepted: <String>['il conto, per favore', 'il conto per favore'],
      helpers: <String>['Il conto,', 'per favore!', 'grazie!'],
      successTitle: 'Lightning fast!',
      successDetail: '“Il conto, per favore!” — +5 XP speed bonus.',
      failDetail: 'Correct: “Il conto, per favore!”',
    ),
    PlClozeChallenge(
      id: 'write-fill',
      skill: PlSkill.writing,
      tag: '5 / 6 · FILL-IN-THE-BLANK',
      name: 'Fill-in-the-Blank',
      xp: 25,
      title: 'Complete Luca’s reply',
      subtitle: '',
      segments: <String>[
        '“Volentieri! ',
        ' verso le otto e ',
        ' una pizza insieme.”',
      ],
      answers: <String>['Arrivo', 'ordiniamo'],
      wordBank: <String>['ordiniamo', 'Arrivo', 'beviamo', 'partiamo'],
      gloss:
          '“Gladly! I’m arriving around eight and we’ll order a pizza together.”',
      bankLabel: 'TAP A VERB FOR THE ACTIVE BLANK',
      checkLabel: 'Check blanks',
      successTitle: 'Verbs on point!',
      successDetail:
          'Arrivo · ordiniamo — both verbs are conjugated correctly.',
      failDetail: 'Correct verbs: “Arrivo” and “ordiniamo”.',
    ),
    PlFreeWriteChallenge(
      id: 'write-free-recall',
      tag: '6 / 6 · FREE RECALL',
      name: 'Free Recall',
      xp: 30,
      levelLabel: 'A2 · MASTERY',
      title: 'Write from memory',
      prompt:
          'You’re running 15 minutes late for dinner with Luca. Message him in Italian to apologize and say when you’ll arrive.',
      checklist: <String>['Apologize', 'Say 15 min late'],
      hint: 'Write your full message in Italian without prompts…',
      minWords: 8,
      maxWords: 25,
      checkLabel: 'Submit response',
      successTitle: 'Message sent!',
      successDetail: 'You apologised and gave a clear arrival time.',
      failDetail:
          'Write at least 8 words: apologise and say you’re 15 minutes late.',
    ),
  ];

  // -------------------------------------------------------------------------
  // Speaking
  // -------------------------------------------------------------------------

  static const List<PlChallenge> speaking = <PlChallenge>[
    PlOralChallenge(
      id: 'oral-roleplay-bill',
      tag: 'ORAL · ROLEPLAY',
      name: 'Ask for the Bill',
      xp: 35,
      layout: PlOralLayout.prompt,
      title: 'Ask for the bill politely',
      body:
          'You’ve finished your espresso at a café in Florence. Ask the barista for the bill and say thank you.',
      cue: '“Mi scusi, posso avere il conto?”',
      transcript: 'Mi scusi, posso avere il conto? Grazie!',
      micTitle: 'Tap to speak',
      micSubtitle: 'Speak naturally · ~5–10 seconds',
      checkLabel: 'Finish lesson',
      successTitle: 'Excellent!',
      successDetail:
          'Polite phrasing and clear pronunciation — ready to finish the lesson!',
      failDetail: 'Missing “avere” — try: “Mi scusi, posso avere il conto?”',
    ),
    PlOralChallenge(
      id: 'oral-shadowing',
      tag: 'ORAL · SHADOWING',
      name: 'Conversational Shadowing',
      xp: 25,
      layout: PlOralLayout.shadow,
      step: '1 / 6',
      title: '“Buongiorno! Vorrei un tavolo per due, per favore.”',
      gloss: '“Good morning! I’d like a table for two, please.”',
      transcript: 'Buongiorno! Vorrei un tavolo per due, per favore.',
      micTitle: 'Tap to shadow',
      micSubtitle: 'Speak along with the rhythm · no pressure',
      checkLabel: 'Check pronunciation',
      successTitle: 'Spot-on rhythm!',
      successDetail:
          'Smooth pronunciation and natural cadence — great shadowing!',
      failDetail: 'Keep the rhythm steady — replay and shadow once more.',
    ),
    PlOralChallenge(
      id: 'oral-fluency',
      tag: 'ORAL · FLUENCY RUN-THROUGH',
      name: 'Fluency Run-through',
      xp: 40,
      layout: PlOralLayout.prompt,
      title: 'Describe your ideal Italian weekend',
      items: <PlOption>[
        PlOption('1. Where you go'),
        PlOption('2. What you eat'),
        PlOption('3. Who you meet'),
      ],
      transcript: 'Vado a Roma, mangio la pizza e incontro i miei amici.',
      micTitle: 'Tap to start flow',
      micSubtitle: 'Fluency over perfection · pause anytime',
      checkLabel: 'Complete run-through',
      successTitle: 'Smooth flow!',
      successDetail: 'You covered all three points without stopping.',
      failDetail: 'Try to mention where you go, what you eat and who you meet.',
    ),
    PlOralChallenge(
      id: 'oral-low-pressure',
      tag: 'ORAL · LOW-PRESSURE ROLEPLAY',
      name: 'Low-Pressure Roleplay',
      xp: 35,
      layout: PlOralLayout.roleplay,
      speaker: 'Marco · Barista',
      step: '4 / 6',
      title: '“Ciao! Cosa ti preparo oggi?”',
      cue: 'Friendly cue: Order a coffee or pastry politely.',
      transcript: 'Un cappuccino e un cornetto, per favore.',
      micTitle: 'Tap to reply',
      micSubtitle: 'No timer · retry as many times as you like',
      checkLabel: 'Send reply',
      successTitle: 'Lovely order!',
      successDetail: 'Natural and polite — Marco is already making it.',
      failDetail: 'Add “per favore” to keep the order polite.',
    ),
    PlOralChallenge(
      id: 'oral-vocab',
      tag: 'ORAL · SENTENCE BUILDING',
      name: 'Vocabulary Sentence Building',
      xp: 25,
      layout: PlOralLayout.targetWords,
      title: 'Build & say a sentence',
      subtitle: 'Include these three travel words in your own spoken sentence.',
      items: <PlOption>[
        PlOption('stazione', subtitle: 'station'),
        PlOption('biglietto', subtitle: 'ticket'),
        PlOption('partire', subtitle: 'to leave'),
      ],
      cue: 'Example: “Compro il biglietto in stazione prima di partire.”',
      transcript: 'Compro il biglietto in stazione prima di partire.',
      micTitle: 'Tap to say your sentence',
      micSubtitle: 'Any natural order works!',
      checkLabel: 'Check sentence',
      successTitle: 'All words used!',
      successDetail: 'stazione · biglietto · partire — great sentence.',
      failDetail: 'Missing “partire” — try to include all three words.',
    ),
    PlOralChallenge(
      id: 'oral-situational',
      tag: 'ORAL · SITUATIONAL Q&A',
      name: 'Situational Q&A',
      xp: 30,
      layout: PlOralLayout.question,
      speaker: 'PHARMACIST ASKS',
      title: '“Da quanti giorni ha questo raffreddore?”',
      gloss: '“How many days have you had this cold?”',
      items: <PlOption>[
        PlOption('“Da tre giorni.”'),
        PlOption('“Solo da ieri sera.”'),
      ],
      transcript: 'Da tre giorni.',
      micTitle: 'Tap to answer',
      micSubtitle: 'Keep it short and natural',
      checkLabel: 'Check answer',
      successTitle: 'Clear answer!',
      successDetail: '“Da tre giorni” — “For three days”.',
      failDetail: 'Answer with “Da…” + time: “Da tre giorni.”',
    ),
    PlOralChallenge(
      id: 'oral-story',
      tag: 'ORAL · STORYTELLING',
      name: 'Picture Storytelling',
      xp: 30,
      layout: PlOralLayout.picture,
      title: 'Tell the story of this scene',
      subtitle:
          'Describe what’s happening in 2–3 sentences. Tap a word chip if you want a cue.',
      items: <PlOption>[
        PlOption('il pizzaiolo'),
        PlOption('forno a legna'),
        PlOption('pizza margherita'),
      ],
      transcript: 'Il pizzaiolo mette la pizza margherita nel forno a legna.',
      micTitle: 'Tap to tell the story',
      micSubtitle: 'Speak freely · pause whenever you need',
      checkLabel: 'Finish story',
      successTitle: 'Vivid story!',
      successDetail: 'You used the scene words naturally.',
      failDetail: 'Try describing who is in the picture and what they do.',
    ),
  ];

  static List<PlChallenge> challengesFor(PlSkill skill) => switch (skill) {
    PlSkill.reading => reading,
    PlSkill.listening => listening,
    PlSkill.speaking => speaking,
    PlSkill.writing => writing,
  };

  /// Minimum correct answers needed to pass a skill trail.
  static int passMarkFor(PlSkill skill) =>
      (challengesFor(skill).length * 0.7).ceil();
}
