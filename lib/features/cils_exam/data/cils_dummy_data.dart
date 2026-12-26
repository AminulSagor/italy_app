import 'package:flutter/material.dart';

import '../../cefr_test/cefr_style.dart';

/// One of the four CILS A2 sections.
class CilsSection {
  const CilsSection({
    required this.name,
    required this.english,
    required this.icon,
    required this.tone,
    required this.solid,
    required this.minutes,
    required this.timeLabel,
    required this.parts,
    required this.partNames,
    required this.questions,
    required this.kind,
    required this.title,
  });

  final String name;
  final String english;
  final IconData icon;
  final CefrTone tone;
  final Color solid;
  final int minutes;
  final String timeLabel;
  final List<String> parts;
  final List<String> partNames;
  final String questions;
  final String kind;

  /// Runner header title, e.g. "Produzione Scritta".
  final String title;
}

class CilsMcq {
  const CilsMcq(this.prompt, this.options, {this.inline = false});

  final String prompt;
  final List<String> options;
  final bool inline;
}

class CilsMessage {
  const CilsMessage(this.from, this.text);

  final String from;
  final String text;
}

class CilsChoice {
  const CilsChoice(this.title, this.text);

  final String title;
  final String text;
}

class CilsAttempt {
  const CilsAttempt({
    required this.date,
    required this.label,
    required this.tone,
    required this.subtitle,
    required this.score,
    required this.delta,
    required this.split,
  });

  final String date;
  final String label;
  final CefrTone tone;
  final String subtitle;
  final int score;
  final String delta;

  /// Relative share of listening / reading / writing / speaking.
  final List<int> split;
}

class CilsSectionResult {
  const CilsSectionResult({
    required this.score,
    required this.p1,
    required this.p2,
    required this.feedback,
    this.rubric = const <(String, String)>[],
    this.auto = true,
  });

  final int score;
  final int p1;
  final int p2;
  final String feedback;
  final List<(String, String)> rubric;
  final bool auto;
}

/// Static copy for the CILS A2 Exam Experience (UI only).
class CilsDummyData {
  CilsDummyData._();

  static const int freeLimit = 3;
  static const int freeUsed = 1;
  static const String footer =
      'Unofficial practice environment · No official CILS certification';

  static const List<CilsSection> sections = <CilsSection>[
    CilsSection(
      name: 'Ascolto',
      english: 'LISTENING',
      icon: Icons.headphones_rounded,
      tone: CefrTone.green,
      solid: Color(0xFF3F7F16),
      minutes: 20,
      timeLabel: '20 mins',
      parts: <String>['Announcements', 'Dialogues'],
      partNames: <String>['Prova 1 · Dialoghi', 'Prova 2 · Annunci'],
      questions: '12 Domande',
      kind: 'Dialoghi e annunci',
      title: 'Ascolto',
    ),
    CilsSection(
      name: 'Lettura',
      english: 'READING',
      icon: Icons.menu_book_rounded,
      tone: CefrTone.peach,
      solid: Color(0xFFB4561E),
      minutes: 30,
      timeLabel: '30 mins',
      parts: <String>['Notice Match', 'Gap-Fill'],
      partNames: <String>['Prova 1 · Completare', 'Prova 2 · Abbinamento'],
      questions: '12 Domande',
      kind: 'Completamento e abbinamento',
      title: 'Lettura',
    ),
    CilsSection(
      name: 'Scrittura',
      english: 'WRITING',
      icon: Icons.edit_rounded,
      tone: CefrTone.blue,
      solid: Color(0xFF2F6FB0),
      minutes: 40,
      timeLabel: '40 mins',
      parts: <String>['Scene Desc.', '3 Replies'],
      partNames: <String>['Prova 1 · Immagine', 'Prova 2 · 3 messaggi'],
      questions: '40–60 parole',
      kind: 'Descrizione e 3 risposte',
      title: 'Produzione Scritta',
    ),
    CilsSection(
      name: 'Orale',
      english: 'SPEAKING',
      icon: Icons.mic_rounded,
      tone: CefrTone.purple,
      solid: Color(0xFF6B3FB0),
      minutes: 10,
      timeLabel: '~4 mins',
      parts: <String>['Role-Play', 'Monologue'],
      partNames: <String>['Prova 1 · Dialogo', 'Prova 2 · Monologo'],
      questions: 'con l’esaminatore AI',
      kind: 'Dialogo e monologo',
      title: 'Produzione orale',
    ),
  ];

  // Listening -------------------------------------------------------------

  static const List<CilsMcq> listeningDialogues = <CilsMcq>[
    CilsMcq('La segreteria apre alle…', <String>[
      'otto e trenta del mattino',
      'nove in punto',
      'dieci e quindici',
    ]),
    CilsMcq('Per iscriversi al corso serve…', <String>[
      'il certificato medico',
      'un documento d’identità',
      'una fotografia recente',
    ]),
    CilsMcq('Le lezioni di italiano iniziano…', <String>[
      'Lunedì',
      'Martedì',
      'Giovedì',
    ], inline: true),
  ];

  static const List<CilsMcq> listeningAnnouncements = <CilsMcq>[
    CilsMcq(
      'Annuncio 1: offerte della settimana nel reparto ortofrutta del supermercato.',
      <String>[
        'Il supermercato è aperto tutti i giorni fino alle 21:00.',
        'Oggi la frutta e la verdura costano il 20% in meno.',
      ],
    ),
    CilsMcq(
      'Annuncio 2: comunicazione alla stazione ferroviaria sui treni regionali.',
      <String>[
        'Il treno regionale per Bologna ha 15 minuti di ritardo.',
        'Puoi fare il biglietto anche a bordo senza sovrapprezzo.',
      ],
    ),
    CilsMcq(
      'Annuncio 3: avviso della farmacia comunale sulle vaccinazioni.',
      <String>[
        'Per il vaccino antinfluenzale è necessario prenotare online.',
        'La farmacia comunale è aperta anche la domenica mattina.',
      ],
    ),
    CilsMcq(
      'Annuncio 4: nuovi orari di apertura della biblioteca civica.',
      <String>[
        'La biblioteca rimane chiusa ogni sabato mattina.',
        'L’ingresso in biblioteca richiede la tessera annuale.',
      ],
    ),
  ];

  // Reading ---------------------------------------------------------------

  static const String clozeTitle = 'Il Centro per l’impiego';

  /// `{0}` is the worked example, `{n}` are the gaps.
  static const String clozeText =
      'Il Centro per l’impiego è un ufficio {0} che aiuta le persone a trovare '
      'lavoro. Gli operatori {1} con te i tuoi documenti e preparano un '
      'curriculum. Al Centro puoi anche {2} gli annunci di lavoro della tua '
      'zona. Il servizio è {3} per tutti i cittadini residenti. Al primo '
      'incontro devi portare un documento d’identità e il {4} fiscale. '
      'L’ufficio è aperto la {5} dalle 9 alle 13. Il martedì e il giovedì è '
      'aperto anche il {6}.';

  static const String clozeExample = 'pubblico';

  static const List<String> clozeBank = <String>[
    'gratuito',
    'scrivono',
    'mattina',
    'codice',
    'aperte',
    'controllano',
    'sera',
    'leggere',
    'pomeriggio',
  ];

  static const List<String> matchPhrases = <String>[
    'Puoi presentare la domanda online o allo sportello del Comune.',
    'Il biglietto dell’autobus costa 1,50 euro.',
    'Orario: dal lunedì al venerdì, dalle 8 alle 14. Telefonare a Marta.',
    'Sarà aperta dalle 9 alle 19, anche il sabato mattina.',
    'Il nuovo numero verde è gratuito anche dal cellulare.',
    'Ci scusiamo per il disturbo: sono lavori urgenti.',
    'La prima lezione di prova è gratuita.',
    'Ogni domenica mattina, frutta e verdura dei produttori della zona.',
  ];

  static const List<String> matchTexts = <String>[
    'Biblioteca comunale: da lunedì 3 marzo la biblioteca cambia orario.',
    'Asilo nido comunale: sono aperte le iscrizioni per il nuovo anno.',
    'Cercasi assistente familiare per una signora anziana a Padova.',
    'Mercato contadino in piazza Garibaldi.',
    'Acqua: interruzione del servizio in via Roma giovedì.',
    'Corso di yoga per principianti nella palestra comunale.',
  ];

  // Writing ---------------------------------------------------------------

  static const List<(String, IconData)> writingImages = <(String, IconData)>[
    ('1 · Pizzeria', Icons.local_pizza_rounded),
    ('2 · Classe', Icons.groups_rounded),
  ];

  static const List<CilsMessage> writingMessages = <CilsMessage>[
    CilsMessage(
      'AMICA · INVITO',
      'Ciao! Sabato sera organizzo una cena a casa mia. Puoi venire? Cosa preferisci mangiare?',
    ),
    CilsMessage(
      'COLLEGA · LAVORO',
      'Buongiorno, domani la riunione è spostata alle 10. Puoi portare i documenti del progetto?',
    ),
    CilsMessage(
      'VICINO · FAVORE',
      'Ciao, parto per il weekend. Potresti dare da mangiare al mio gatto sabato e domenica?',
    ),
  ];

  // Oral ------------------------------------------------------------------

  static const List<CilsChoice> oralSituations = <CilsChoice>[
    CilsChoice(
      'SITUAZIONE A',
      'Vuoi iscrivere tuo figlio a un corso di nuoto. Vai in piscina e chiedi informazioni su orari, prezzi e documenti.',
    ),
    CilsChoice(
      'SITUAZIONE B',
      'Hai cambiato casa. Vai all’ufficio anagrafe del Comune per chiedere come cambiare la residenza.',
    ),
  ];

  static const List<List<(bool, String)>> oralChats = <List<(bool, String)>>[
    <(bool, String)>[
      (true, 'Buongiorno! Come posso aiutarla?'),
      (false, 'Buongiorno, vorrei iscrivere mio figlio al corso di nuoto.'),
      (
        true,
        'Benissimo. Quanti anni ha suo figlio? Preferisce il corso del mattino o del pomeriggio?',
      ),
    ],
    <(bool, String)>[
      (true, 'Buongiorno! Come posso aiutarla?'),
      (
        false,
        'Buongiorno. Mi sono trasferito in via Roma e devo cambiare la residenza.',
      ),
      (
        true,
        'Certo. Ha già il contratto d’affitto della nuova casa? Vive da solo o con la famiglia?',
      ),
    ],
  ];

  static const List<CilsChoice> oralTopics = <CilsChoice>[
    CilsChoice(
      'La tua giornata tipica',
      'Puoi parlare di: a che ora ti alzi, cosa fai la mattina, il lavoro o la scuola, la sera.',
    ),
    CilsChoice(
      'Una festa importante nel tuo Paese',
      'Puoi parlare di: quando è, con chi la passi, cosa fate, cosa mangiate.',
    ),
  ];

  static const List<(String, String)> oralHowTo = <(String, String)>[
    (
      'Esaminatore AI:',
      ' parla con te a voce, come un esaminatore vero. Ascolta e rispondi parlando: non devi scrivere niente.',
    ),
    (
      'Prova 1 · Dialogo (2–3 minuti):',
      ' scegli 1 situazione su 2. L’esaminatore fa un personaggio, per esempio un impiegato, e tu parli con lui.',
    ),
    (
      'Prova 2 · Monologo (circa 1 minuto e mezzo):',
      ' scegli 1 argomento su 2 e parla da solo. Se ti fermi, l’esaminatore ti fa una domanda per aiutarti.',
    ),
    (
      'Una sola registrazione:',
      ' non puoi fermarti o ripetere. Parla con calma, in un posto tranquillo.',
    ),
  ];

  // History ---------------------------------------------------------------

  static const List<CilsAttempt> attempts = <CilsAttempt>[
    CilsAttempt(
      date: 'Nov 18, 2026',
      label: 'LATEST',
      tone: CefrTone.green,
      subtitle: 'Full CILS A2 Simulation · 1h 42m',
      score: 82,
      delta: '+11 pts',
      split: <int>[3, 3, 2, 3],
    ),
    CilsAttempt(
      date: 'Nov 04, 2026',
      label: 'PASSED',
      tone: CefrTone.blue,
      subtitle: 'Full CILS A2 Simulation · 1h 48m',
      score: 71,
      delta: '+13 pts',
      split: <int>[2, 3, 2, 2],
    ),
    CilsAttempt(
      date: 'Oct 21, 2026',
      label: 'NEEDS REVIEW',
      tone: CefrTone.peach,
      subtitle: 'Full CILS A2 Simulation · 1h 55m',
      score: 58,
      delta: '+4 pts',
      split: <int>[2, 2, 1, 2],
    ),
    CilsAttempt(
      date: 'Oct 07, 2026',
      label: 'NEEDS REVIEW',
      tone: CefrTone.peach,
      subtitle: 'Practice Mock · 1h 50m',
      score: 54,
      delta: '+2 pts',
      split: <int>[2, 1, 2, 1],
    ),
    CilsAttempt(
      date: 'Sep 22, 2026',
      label: 'BASELINE',
      tone: CefrTone.yellow,
      subtitle: 'Diagnostic Mock · 1h 58m',
      score: 52,
      delta: 'First try',
      split: <int>[1, 2, 1, 1],
    ),
  ];

  // Results ---------------------------------------------------------------

  static const List<CilsSectionResult> passedResults = <CilsSectionResult>[
    CilsSectionResult(
      score: 10,
      p1: 5,
      p2: 5,
      feedback:
          'Ottima comprensione di annunci quotidiani e orari; ripassa le espressioni di tempo nella Parte 1, domanda 4.',
    ),
    CilsSectionResult(
      score: 9,
      p1: 5,
      p2: 4,
      feedback:
          'Scelta lessicale precisa nel contesto; ricontrolla i collegamenti negli avvisi pubblici della Parte 2.',
    ),
    CilsSectionResult(
      score: 10,
      p1: 5,
      p2: 5,
      auto: false,
      feedback: '',
      rubric: <(String, String)>[
        (
          'PARTE 1 · COMPITO E LESSICO',
          'Descrizione chiara della scena in pizzeria con verbi quotidiani corretti; ripassa le preposizioni articolate (nel/vicino al).',
        ),
        (
          'PARTE 2 · COERENZA E GRAMMATICA A2',
          'Tutte e tre le risposte brevi rispettano il limite di parole, con saluti cortesi e uso coerente del presente.',
        ),
      ],
    ),
    CilsSectionResult(
      score: 10,
      p1: 5,
      p2: 5,
      auto: false,
      feedback: '',
      rubric: <(String, String)>[
        (
          'PARTE 1 · GIOCO DI RUOLO',
          'Turni di parola naturali e registro cortese nel confermare gli orari e fare domande di approfondimento.',
        ),
        (
          'PARTE 2 · MONOLOGO',
          'Buona scorrevolezza e pronuncia chiara; aggiungi connettivi (poi, dopo) quando racconti le abitudini passate.',
        ),
      ],
    ),
  ];

  static const CilsSectionResult failedListening = CilsSectionResult(
    score: 4,
    p1: 2,
    p2: 2,
    feedback:
        'Ripassa gli annunci quotidiani, gli orari e i numeri; alcune espressioni di tempo nella Parte 1 e nella Parte 2 non sono state colte.',
  );
}
