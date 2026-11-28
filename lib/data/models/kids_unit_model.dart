import 'package:flutter/material.dart';

enum KidsUnitGameKind {
  wordFox,
  matching,
  bubbles,
  coloring,
  storybook,
  videos,
}

enum NatureSceneTheme {
  sunnyMeadow,
  starlightRiver,
  coralLagoon,
  rainbowForest,
  mountainSunrise,
}

class UnitMediaDefault {
  final String songTitle;
  final NatureSceneTheme scene;
  final List<String> lyrics;
  final String? bundledAudioAsset;
  final String? bundledVideoAsset;

  const UnitMediaDefault({
    required this.songTitle,
    required this.scene,
    required this.lyrics,
    this.bundledAudioAsset,
    this.bundledVideoAsset,
  });
}

/// Complete 8-Unit specification for a single unit inside any Kids Level (1–5).
/// Maps 1-to-1 with `CurriculumSeeds` unit ranges so zero letters, phonics rules,
/// or words are omitted while delivering short, playful Duolingo-style bursts.
class KidsUnitSpec {
  final int levelNumber;
  final int unitNumber; // 1..8
  final String title;
  final String subtitle;
  final String badgeEmoji;
  final Color color;
  final Color lipColor;
  final Color pastelBg;

  // 0-based slices [start, end) inside DB exercise lists for listening & reading
  final int listenStart;
  final int listenEnd;
  final int readStart;
  final int readEnd;

  // 0-based index slice [start, end) inside Level 1 alphabetData (26 letters) or lvl2..5 tracing lists
  final int traceStart;
  final int traceEnd;

  // Unit-specific Speaking Quest cards (3-5 items per unit for focused bursts)
  final List<Map<String, String>> speakingWords;

  // Featured Mini-Game integrated into this unit's path
  final KidsUnitGameKind featuredGame;
  final String featuredGameLabel;
  final int featuredGameIndex;

  // Unit-scoped Word Fox / Bubble challenges (keeps mini-games 100% relevant to unit!)
  final List<Map<String, dynamic>> wordFoxPuzzles;
  final List<Map<String, String>> bubbleChallenges;

  // Whether a Treasure Chest milestone appears right after completing this unit
  final bool hasChestAfter;

  const KidsUnitSpec({
    required this.levelNumber,
    required this.unitNumber,
    required this.title,
    required this.subtitle,
    required this.badgeEmoji,
    required this.color,
    required this.lipColor,
    required this.pastelBg,
    required this.listenStart,
    required this.listenEnd,
    required this.readStart,
    required this.readEnd,
    required this.traceStart,
    required this.traceEnd,
    required this.speakingWords,
    required this.featuredGame,
    required this.featuredGameLabel,
    required this.featuredGameIndex,
    required this.wordFoxPuzzles,
    required this.bubbleChallenges,
    this.hasChestAfter = false,
  });

  String get unitId => 'lvl_${levelNumber}_u_$unitNumber';
}

class KidsUnitsCatalog {
  static const List<List<Color>> _unitPalette = [
    [Color(0xFF58CC02), Color(0xFF3F9A00), Color(0xFFECFCCB)], // 1 Fresh Green
    [Color(0xFF0EA5E9), Color(0xFF0369A1), Color(0xFFE0F2FE)], // 2 Sky Blue
    [Color(0xFF9333EA), Color(0xFF6B21A8), Color(0xFFF3E8FF)], // 3 Cosmic Purple
    [Color(0xFFFF8A3D), Color(0xFFD95D14), Color(0xFFFFEDD5)], // 4 Fox Orange
    [Color(0xFFEC4899), Color(0xFFBE185D), Color(0xFFFCE7F3)], // 5 Berry Pink
    [Color(0xFF14B8A6), Color(0xFF0F766E), Color(0xFFCCFBF1)], // 6 Lagoon Teal
    [Color(0xFF6366F1), Color(0xFF4338CA), Color(0xFFE0E7FF)], // 7 Indigo Star
    [Color(0xFFEAB308), Color(0xFFB45309), Color(0xFFFEF3C7)], // 8 Crown Gold
  ];

  static Map<String, String> _sw(String word, String phonics, String emoji, [String? imgKey]) {
    final key = imgKey ?? word.toLowerCase();
    return {
      'word': word.toUpperCase(),
      'phonics': phonics,
      'image': 'assets/phonics/items/$key.png',
      'emoji': emoji,
    };
  }

  static Map<String, dynamic> _wf(
    String targetWord,
    List<String> slots,
    String missing,
    String emoji,
    List<String> options,
  ) =>
      {
        'targetWord': targetWord,
        'slots': slots,
        'missing': missing,
        'emoji': emoji,
        'options': options,
      };

  static Map<String, String> _bb(String target, String word, String hint, String options) => {
        'target': target,
        'word': word,
        'hint': hint,
        'options': options,
      };

  static KidsUnitGameKind _featuredGameFor(int unitNumber) {
    switch (unitNumber) {
      case 1:
        return KidsUnitGameKind.wordFox;
      case 2:
        return KidsUnitGameKind.matching;
      case 3:
        return KidsUnitGameKind.bubbles;
      case 4:
        return KidsUnitGameKind.coloring;
      case 5:
        return KidsUnitGameKind.wordFox;
      case 6:
        return KidsUnitGameKind.videos;
      case 7:
        return KidsUnitGameKind.bubbles;
      default:
        return KidsUnitGameKind.storybook;
    }
  }

  static String _featuredLabelFor(int unitNumber) {
    switch (unitNumber) {
      case 1:
        return 'Word Fox';
      case 2:
        return 'Match Cards';
      case 3:
        return 'Bubble Pop';
      case 4:
        return 'Smart Color';
      case 5:
        return 'Word Fox';
      case 6:
        return 'Phonics TV';
      case 7:
        return 'Bubble Pop';
      default:
        return 'Storybook';
    }
  }

  static List<KidsUnitSpec> getUnitsForLevel(int levelNumber) {
    switch (levelNumber) {
      case 1:
        return _buildLevel1();
      case 2:
        return _buildLevel2();
      case 3:
        return _buildLevel3();
      case 4:
        return _buildLevel4();
      case 5:
        return _buildLevel5();
      default:
        return _buildLevel1();
    }
  }

  static KidsUnitSpec _makeUnit({
    required int level,
    required int unit,
    required String title,
    required String subtitle,
    required String emoji,
    required int listenStart,
    required int listenEnd,
    required int readStart,
    required int readEnd,
    required int traceStart,
    required int traceEnd,
    required List<Map<String, String>> speakingWords,
    required List<Map<String, dynamic>> wordFoxPuzzles,
    required List<Map<String, String>> bubbleChallenges,
    int? featuredGameIndex,
  }) {
    final pal = _unitPalette[(unit - 1) % _unitPalette.length];
    return KidsUnitSpec(
      levelNumber: level,
      unitNumber: unit,
      title: title,
      subtitle: subtitle,
      badgeEmoji: emoji,
      color: pal[0],
      lipColor: pal[1],
      pastelBg: pal[2],
      listenStart: listenStart,
      listenEnd: listenEnd,
      readStart: readStart,
      readEnd: readEnd,
      traceStart: traceStart,
      traceEnd: traceEnd,
      speakingWords: speakingWords,
      featuredGame: _featuredGameFor(unit),
      featuredGameLabel: _featuredLabelFor(unit),
      featuredGameIndex: featuredGameIndex ?? ((unit - 1) % 3),
      wordFoxPuzzles: wordFoxPuzzles,
      bubbleChallenges: bubbleChallenges,
      hasChestAfter: unit % 2 == 0, // Chest milestone after Units 2, 4, 6, 8!
    );
  }

  // ===========================================================================
  // LEVEL 1: COMPLETE ALPHABET A–Z (8 UNITS, 100% OF A–Z PRESERVED)
  // ===========================================================================
  static List<KidsUnitSpec> _buildLevel1() => [
        _makeUnit(
          level: 1,
          unit: 1,
          title: 'Aa • Bb • Cc',
          subtitle: 'Apple, Bear & Cat',
          emoji: '🍎',
          listenStart: 0,
          listenEnd: 3,
          readStart: 0,
          readEnd: 6,
          traceStart: 0,
          traceEnd: 3,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('APPLE', 'A is for Apple', '🍎'),
            _sw('BEAR', 'B is for Bear', '🧸'),
            _sw('CAT', 'C is for Cat', '🐱'),
          ],
          wordFoxPuzzles: [
            _wf('APPLE', ['?', 'P', 'P', 'L', 'E'], 'A', '🍎', ['A', 'B', 'C', 'O']),
            _wf('BEAR', ['?', 'E', 'A', 'R'], 'B', '🧸', ['B', 'D', 'P', 'R']),
            _wf('CAT', ['?', 'A', 'T'], 'C', '🐱', ['C', 'K', 'S', 'G']),
          ],
          bubbleChallenges: [
            _bb('A', 'Apple', 'Letter A (Apple)', 'A,B,C,O'),
            _bb('B', 'Bear', 'Letter B (Bear)', 'B,D,P,A'),
            _bb('C', 'Cat', 'Letter C (Cat)', 'C,G,S,B'),
          ],
        ),
        _makeUnit(
          level: 1,
          unit: 2,
          title: 'Dd • Ee • Ff',
          subtitle: 'Dog, Elephant & Fish',
          emoji: '🐶',
          listenStart: 3,
          listenEnd: 6,
          readStart: 6,
          readEnd: 12,
          traceStart: 3,
          traceEnd: 6,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('DOG', 'D is for Dog', '🐶'),
            _sw('ELEPHANT', 'E is for Elephant', '🐘'),
            _sw('FISH', 'F is for Fish', '🐟'),
          ],
          wordFoxPuzzles: [
            _wf('DOG', ['?', 'O', 'G'], 'D', '🐶', ['D', 'B', 'T', 'G']),
            _wf('EGG', ['?', 'G', 'G'], 'E', '🥚', ['E', 'A', 'I', 'O']),
            _wf('FISH', ['?', 'I', 'S', 'H'], 'F', '🐟', ['F', 'V', 'S', 'P']),
          ],
          bubbleChallenges: [
            _bb('D', 'Dog', 'Letter D (Dog)', 'D,B,P,F'),
            _bb('E', 'Elephant', 'Letter E (Elephant)', 'E,A,F,I'),
            _bb('F', 'Fish', 'Letter F (Fish)', 'F,E,D,T'),
          ],
        ),
        _makeUnit(
          level: 1,
          unit: 3,
          title: 'Gg • Hh • Ii',
          subtitle: 'Goat, Hat & Igloo',
          emoji: '🐐',
          listenStart: 6,
          listenEnd: 9,
          readStart: 12,
          readEnd: 18,
          traceStart: 6,
          traceEnd: 9,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('GOAT', 'G is for Goat', '🐐'),
            _sw('HAT', 'H is for Hat', '🎩'),
            _sw('IGLOO', 'I is for Igloo', '🧊'),
          ],
          wordFoxPuzzles: [
            _wf('GOAT', ['?', 'O', 'A', 'T'], 'G', '🐐', ['G', 'C', 'Q', 'H']),
            _wf('HAT', ['?', 'A', 'T'], 'H', '🎩', ['H', 'N', 'M', 'G']),
            _wf('IGLOO', ['?', 'G', 'L', 'O', 'O'], 'I', '🧊', ['I', 'E', 'L', 'A']),
          ],
          bubbleChallenges: [
            _bb('G', 'Goat', 'Letter G (Goat)', 'G,C,Q,J'),
            _bb('H', 'Hat', 'Letter H (Hat)', 'H,N,K,I'),
            _bb('I', 'Igloo', 'Letter I (Igloo)', 'I,L,E,Y'),
          ],
        ),
        _makeUnit(
          level: 1,
          unit: 4,
          title: 'Jj • Kk • Ll',
          subtitle: 'Jam, Key & Lion',
          emoji: '🦁',
          listenStart: 9,
          listenEnd: 12,
          readStart: 18,
          readEnd: 24,
          traceStart: 9,
          traceEnd: 12,
          featuredGameIndex: 1,
          speakingWords: [
            _sw('JAM', 'J is for Jam', '🍓'),
            _sw('KEY', 'K is for Key', '🗝️'),
            _sw('LION', 'L is for Lion', '🦁'),
          ],
          wordFoxPuzzles: [
            _wf('JAM', ['?', 'A', 'M'], 'J', '🍓', ['J', 'G', 'I', 'Y']),
            _wf('KEY', ['?', 'E', 'Y'], 'K', '🗝️', ['K', 'C', 'H', 'X']),
            _wf('LION', ['?', 'I', 'O', 'N'], 'L', '🦁', ['L', 'I', 'T', 'J']),
          ],
          bubbleChallenges: [
            _bb('J', 'Jam', 'Letter J (Jam)', 'J,G,Y,I'),
            _bb('K', 'Key', 'Letter K (Key)', 'K,C,H,X'),
            _bb('L', 'Lion', 'Letter L (Lion)', 'L,T,I,J'),
          ],
        ),
        _makeUnit(
          level: 1,
          unit: 5,
          title: 'Mm • Nn • Oo',
          subtitle: 'Monkey, Nest & Octopus',
          emoji: '🐵',
          listenStart: 12,
          listenEnd: 15,
          readStart: 24,
          readEnd: 30,
          traceStart: 12,
          traceEnd: 15,
          featuredGameIndex: 1,
          speakingWords: [
            _sw('MONKEY', 'M is for Monkey', '🐵'),
            _sw('NEST', 'N is for Nest', '🪺'),
            _sw('OCTOPUS', 'O is for Octopus', '🐙'),
          ],
          wordFoxPuzzles: [
            _wf('MOON', ['?', 'O', 'O', 'N'], 'M', '🌙', ['M', 'N', 'W', 'H']),
            _wf('NEST', ['?', 'E', 'S', 'T'], 'N', '🪺', ['N', 'M', 'U', 'H']),
            _wf('OWL', ['?', 'W', 'L'], 'O', '🦉', ['O', 'Q', 'A', 'U']),
          ],
          bubbleChallenges: [
            _bb('M', 'Monkey', 'Letter M (Monkey)', 'M,N,W,V'),
            _bb('N', 'Nest', 'Letter N (Nest)', 'N,M,H,U'),
            _bb('O', 'Octopus', 'Letter O (Octopus)', 'O,Q,C,G'),
          ],
        ),
        _makeUnit(
          level: 1,
          unit: 6,
          title: 'Pp • Qq • Rr',
          subtitle: 'Panda, Queen & Rabbit',
          emoji: '🐼',
          listenStart: 15,
          listenEnd: 18,
          readStart: 30,
          readEnd: 36,
          traceStart: 15,
          traceEnd: 18,
          featuredGameIndex: 1,
          speakingWords: [
            _sw('PANDA', 'P is for Panda', '🐼'),
            _sw('QUEEN', 'Q is for Queen', '👑'),
            _sw('RABBIT', 'R is for Rabbit', '🐰'),
          ],
          wordFoxPuzzles: [
            _wf('PEN', ['?', 'E', 'N'], 'P', '🖊️', ['P', 'B', 'R', 'D']),
            _wf('QUEEN', ['?', 'U', 'E', 'E', 'N'], 'Q', '👑', ['Q', 'O', 'G', 'K']),
            _wf('ROBOT', ['?', 'O', 'B', 'O', 'T'], 'R', '🤖', ['R', 'P', 'K', 'B']),
          ],
          bubbleChallenges: [
            _bb('P', 'Panda', 'Letter P (Panda)', 'P,B,R,D'),
            _bb('Q', 'Queen', 'Letter Q (Queen)', 'Q,O,K,G'),
            _bb('R', 'Rabbit', 'Letter R (Rabbit)', 'R,P,B,K'),
          ],
        ),
        _makeUnit(
          level: 1,
          unit: 7,
          title: 'Ss • Tt • Uu',
          subtitle: 'Sun, Tiger & Umbrella',
          emoji: '☀️',
          listenStart: 18,
          listenEnd: 21,
          readStart: 36,
          readEnd: 42,
          traceStart: 18,
          traceEnd: 21,
          featuredGameIndex: 2,
          speakingWords: [
            _sw('SUN', 'S is for Sun', '☀️'),
            _sw('TIGER', 'T is for Tiger', '🐯'),
            _sw('UMBRELLA', 'U is for Umbrella', '☂️'),
          ],
          wordFoxPuzzles: [
            _wf('SUN', ['?', 'U', 'N'], 'S', '☀️', ['S', 'C', 'Z', 'T']),
            _wf('TENT', ['?', 'E', 'N', 'T'], 'T', '⛺', ['T', 'F', 'L', 'I']),
            _wf('UP', ['?', 'P'], 'U', '⬆️', ['U', 'V', 'W', 'O']),
          ],
          bubbleChallenges: [
            _bb('S', 'Sun', 'Letter S (Sun)', 'S,C,Z,T'),
            _bb('T', 'Tiger', 'Letter T (Tiger)', 'T,L,F,I'),
            _bb('U', 'Umbrella', 'Letter U (Umbrella)', 'U,V,W,O'),
          ],
        ),
        _makeUnit(
          level: 1,
          unit: 8,
          title: 'Vv • Ww • Xx • Yy • Zz',
          subtitle: 'Van, Watch, Fox, Yo-yo & Zebra',
          emoji: '🦓',
          listenStart: 21,
          listenEnd: 26,
          readStart: 42,
          readEnd: 47,
          traceStart: 21,
          traceEnd: 26,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('VAN', 'V is for Van', '🚐'),
            _sw('WATCH', 'W is for Watch', '⌚'),
            _sw('FOX', 'X ends Fox', '🦊'),
            _sw('ZEBRA', 'Z is for Zebra', '🦓'),
          ],
          wordFoxPuzzles: [
            _wf('VAN', ['?', 'A', 'N'], 'V', '🚐', ['V', 'W', 'U', 'F']),
            _wf('WEB', ['?', 'E', 'B'], 'W', '🕸️', ['W', 'M', 'V', 'N']),
            _wf('FOX', ['F', 'O', '?'], 'X', '🦊', ['X', 'S', 'Z', 'K']),
            _wf('ZOO', ['?', 'O', 'O'], 'Z', '🦓', ['Z', 'S', 'N', 'Y']),
          ],
          bubbleChallenges: [
            _bb('V', 'Van', 'Letter V (Van)', 'V,W,U,Y'),
            _bb('W', 'Watch', 'Letter W (Watch)', 'W,M,V,N'),
            _bb('X', 'Fox', 'Letter X (Fox)', 'X,K,S,Z'),
            _bb('Y', 'Yo-yo', 'Letter Y (Yo-yo)', 'Y,V,U,I'),
            _bb('Z', 'Zebra', 'Letter Z (Zebra)', 'Z,S,N,X'),
          ],
        ),
      ];

  // ===========================================================================
  // LEVEL 2: SHORT VOWELS & CVC WORD FAMILIES (8 UNITS)
  // ===========================================================================
  static List<KidsUnitSpec> _buildLevel2() => [
        _makeUnit(
          level: 2,
          unit: 1,
          title: 'Short a • -am & -an',
          subtitle: 'Ram, Jam & Fan',
          emoji: '🍓',
          listenStart: 0,
          listenEnd: 3,
          readStart: 0,
          readEnd: 3,
          traceStart: 0,
          traceEnd: 3,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('RAM', 'Short a • Ram', '🐏'),
            _sw('JAM', 'Short a • Jam', '🍓'),
            _sw('FAN', 'Short a • Fan', '🪭'),
          ],
          wordFoxPuzzles: [
            _wf('JAM', ['J', '?'], 'AM', '🍓', ['AM', 'AN', 'AT', 'IG']),
            _wf('FAN', ['F', '?'], 'AN', '🪭', ['AN', 'AM', 'AT', 'EN']),
          ],
          bubbleChallenges: [
            _bb('AM', 'Jam', '-AM family (Jam)', 'AM,AN,AT,IG'),
            _bb('AN', 'Fan', '-AN family (Fan)', 'AN,AM,ED,OP'),
          ],
        ),
        _makeUnit(
          level: 2,
          unit: 2,
          title: 'Short a • -ag, -ap & -at',
          subtitle: 'Bag, Cap & Bat',
          emoji: '🧢',
          listenStart: 3,
          listenEnd: 6,
          readStart: 3,
          readEnd: 6,
          traceStart: 3,
          traceEnd: 6,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('BAG', 'Short a • Bag', '🎒'),
            _sw('CAP', 'Short a • Cap', '🧢'),
            _sw('BAT', 'Short a • Bat', '🦇'),
          ],
          wordFoxPuzzles: [
            _wf('BAG', ['B', '?'], 'AG', '🎒', ['AG', 'AP', 'AT', 'OG']),
            _wf('CAT', ['C', '?'], 'AT', '🐱', ['AT', 'AN', 'AG', 'OT']),
          ],
          bubbleChallenges: [
            _bb('AG', 'Bag', '-AG family (Bag)', 'AG,AP,AT,UG'),
            _bb('AT', 'Cat', '-AT family (Cat)', 'AT,AN,OT,IT'),
          ],
        ),
        _makeUnit(
          level: 2,
          unit: 3,
          title: 'Short e • -eb, -et & -en',
          subtitle: 'Web, Jet & Hen',
          emoji: '🐔',
          listenStart: 6,
          listenEnd: 9,
          readStart: 6,
          readEnd: 9,
          traceStart: 6,
          traceEnd: 9,
          featuredGameIndex: 1,
          speakingWords: [
            _sw('WEB', 'Short e • Web', '🕸️'),
            _sw('JET', 'Short e • Jet', '✈️'),
            _sw('HEN', 'Short e • Hen', '🐔'),
          ],
          wordFoxPuzzles: [
            _wf('JET', ['J', '?'], 'ET', '✈️', ['ET', 'EN', 'AT', 'IT']),
            _wf('HEN', ['H', '?', 'N'], 'E', '🐔', ['E', 'A', 'I', 'O']),
          ],
          bubbleChallenges: [
            _bb('ET', 'Jet', '-ET family (Jet)', 'ET,EN,AT,IG'),
            _bb('EN', 'Hen', '-EN family (Hen)', 'EN,ET,AN,IN'),
          ],
        ),
        _makeUnit(
          level: 2,
          unit: 4,
          title: 'Short i • -ib, -ip & -id',
          subtitle: 'Bib, Zip & Kid',
          emoji: '🤐',
          listenStart: 9,
          listenEnd: 12,
          readStart: 9,
          readEnd: 12,
          traceStart: 0,
          traceEnd: 3,
          featuredGameIndex: 2,
          speakingWords: [
            _sw('BIB', 'Short i • Bib', '👶'),
            _sw('ZIP', 'Short i • Zip', '🤐'),
            _sw('KID', 'Short i • Kid', '🧒'),
          ],
          wordFoxPuzzles: [
            _wf('ZIP', ['Z', '?', 'P'], 'I', '🤐', ['I', 'A', 'E', 'O']),
            _wf('KID', ['K', '?'], 'ID', '🧒', ['ID', 'IP', 'ED', 'AD']),
          ],
          bubbleChallenges: [
            _bb('IP', 'Zip', '-IP family (Zip)', 'IP,ID,AP,OP'),
            _bb('IB', 'Bib', '-IB family (Bib)', 'IB,ID,AB,UB'),
          ],
        ),
        _makeUnit(
          level: 2,
          unit: 5,
          title: 'Short i • -in, -ig & -ix',
          subtitle: 'Pin, Fig & Six',
          emoji: '📌',
          listenStart: 12,
          listenEnd: 15,
          readStart: 12,
          readEnd: 15,
          traceStart: 3,
          traceEnd: 6,
          featuredGameIndex: 2,
          speakingWords: [
            _sw('PIN', 'Short i • Pin', '📌'),
            _sw('FIG', 'Short i • Fig', '🫐'),
            _sw('SIX', 'Short i • Six', '6️⃣'),
          ],
          wordFoxPuzzles: [
            _wf('PIG', ['P', '?'], 'IG', '🐷', ['IG', 'IN', 'OG', 'UG']),
            _wf('PIN', ['P', '?'], 'IN', '📌', ['IN', 'IG', 'AN', 'EN']),
          ],
          bubbleChallenges: [
            _bb('IG', 'Fig', '-IG family (Fig)', 'IG,IN,AG,OG'),
            _bb('IN', 'Pin', '-IN family (Pin)', 'IN,IG,AN,UN'),
          ],
        ),
        _makeUnit(
          level: 2,
          unit: 6,
          title: 'Short o • -ot, -op & -og',
          subtitle: 'Octopus, Pot & Top',
          emoji: '🐙',
          listenStart: 15,
          listenEnd: 18,
          readStart: 15,
          readEnd: 18,
          traceStart: 6,
          traceEnd: 9,
          featuredGameIndex: 3,
          speakingWords: [
            _sw('POT', 'Short o • Pot', '🍲'),
            _sw('TOP', 'Short o • Top', '🪀'),
            _sw('OCTOPUS', 'Short o • Octopus', '🐙'),
          ],
          wordFoxPuzzles: [
            _wf('POT', ['P', '?', 'T'], 'O', '🍲', ['O', 'A', 'I', 'U']),
            _wf('TOP', ['T', '?'], 'OP', '🪀', ['OP', 'OT', 'AP', 'UP']),
          ],
          bubbleChallenges: [
            _bb('OT', 'Pot', '-OT family (Pot)', 'OT,OP,AT,UT'),
            _bb('OP', 'Top', '-OP family (Top)', 'OP,OT,IP,UP'),
          ],
        ),
        _makeUnit(
          level: 2,
          unit: 7,
          title: 'Short u • -ug & -up',
          subtitle: 'Bug, Cup & Pup',
          emoji: '🐞',
          listenStart: 18,
          listenEnd: 21,
          readStart: 18,
          readEnd: 21,
          traceStart: 0,
          traceEnd: 4,
          featuredGameIndex: 3,
          speakingWords: [
            _sw('BUG', 'Short u • Bug', '🐞'),
            _sw('CUP', 'Short u • Cup', '🥤'),
            _sw('PUP', 'Short u • Pup', '🐶'),
          ],
          wordFoxPuzzles: [
            _wf('BUG', ['B', '?'], 'UG', '🐞', ['UG', 'UP', 'IG', 'OG']),
            _wf('CUP', ['C', '?', 'P'], 'U', '🥤', ['U', 'A', 'O', 'I']),
          ],
          bubbleChallenges: [
            _bb('UG', 'Bug', '-UG family (Bug)', 'UG,UP,IG,OG'),
            _bb('UP', 'Cup', '-UP family (Cup)', 'UP,UG,OP,AP'),
          ],
        ),
        _makeUnit(
          level: 2,
          unit: 8,
          title: 'Short u • -ut, -ub & -un',
          subtitle: 'Nut, Tub, Bun & Sun',
          emoji: '☀️',
          listenStart: 21,
          listenEnd: 24,
          readStart: 21,
          readEnd: 24,
          traceStart: 4,
          traceEnd: 9,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('NUT', 'Short u • Nut', '🥜'),
            _sw('TUB', 'Short u • Tub', '🛁'),
            _sw('SUN', 'Short u • Sun', '☀️'),
          ],
          wordFoxPuzzles: [
            _wf('SUN', ['S', '?', 'N'], 'U', '☀️', ['U', 'A', 'O', 'E']),
            _wf('TUB', ['T', '?'], 'UB', '🛁', ['UB', 'UT', 'UN', 'OB']),
          ],
          bubbleChallenges: [
            _bb('UT', 'Nut', '-UT family (Nut)', 'UT,UB,UN,OT'),
            _bb('UN', 'Bun', '-UN family (Bun)', 'UN,UT,AN,IN'),
          ],
        ),
      ];

  // ===========================================================================
  // LEVEL 3: LONG VOWELS, MAGIC E & VOWEL TEAMS (8 UNITS)
  // ===========================================================================
  static List<KidsUnitSpec> _buildLevel3() => [
        _makeUnit(
          level: 3,
          unit: 1,
          title: 'Long a • Magic e (a_e)',
          subtitle: 'Cake, Lake & Game',
          emoji: '🎂',
          listenStart: 0,
          listenEnd: 3,
          readStart: 0,
          readEnd: 3,
          traceStart: 0,
          traceEnd: 3,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('CAKE', 'Magic e • Cake', '🎂'),
            _sw('LAKE', 'Magic e • Lake', '🌊'),
            _sw('GAME', 'Magic e • Game', '🎮'),
          ],
          wordFoxPuzzles: [
            _wf('CAKE', ['C', 'A', 'K', '?'], 'E', '🎂', ['E', 'A', 'O', 'I']),
            _wf('LAKE', ['L', '?', 'K', 'E'], 'A', '🌊', ['A', 'I', 'O', 'U']),
          ],
          bubbleChallenges: [
            _bb('AKE', 'Cake', 'Magic e -AKE (Cake)', 'AKE,IKE,OKE,UKE'),
            _bb('AME', 'Game', 'Magic e -AME (Game)', 'AME,IME,OME,AKE'),
          ],
        ),
        _makeUnit(
          level: 3,
          unit: 2,
          title: 'Long i • Magic e (i_e)',
          subtitle: 'Bike, Kite & Five',
          emoji: '🚲',
          listenStart: 3,
          listenEnd: 6,
          readStart: 3,
          readEnd: 6,
          traceStart: 3,
          traceEnd: 5,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('BIKE', 'Magic e • Bike', '🚲'),
            _sw('KITE', 'Magic e • Kite', '🪁'),
            _sw('FIVE', 'Magic e • Five', '5️⃣'),
          ],
          wordFoxPuzzles: [
            _wf('BIKE', ['B', '?', 'K', 'E'], 'I', '🚲', ['I', 'A', 'E', 'O']),
            _wf('KITE', ['K', 'I', 'T', '?'], 'E', '🪁', ['E', 'A', 'I', 'U']),
          ],
          bubbleChallenges: [
            _bb('IKE', 'Bike', 'Magic e -IKE (Bike)', 'IKE,AKE,ITE,INE'),
            _bb('ITE', 'Kite', 'Magic e -ITE (Kite)', 'ITE,IKE,ATE,OTE'),
          ],
        ),
        _makeUnit(
          level: 3,
          unit: 3,
          title: 'Long o & u • Magic e',
          subtitle: 'Bone, Rose & Cube',
          emoji: '🌹',
          listenStart: 6,
          listenEnd: 9,
          readStart: 6,
          readEnd: 9,
          traceStart: 0,
          traceEnd: 2,
          featuredGameIndex: 1,
          speakingWords: [
            _sw('BONE', 'Magic e • Bone', '🦴'),
            _sw('ROSE', 'Magic e • Rose', '🌹'),
            _sw('CUBE', 'Magic e • Cube', '🧊'),
          ],
          wordFoxPuzzles: [
            _wf('ROSE', ['R', 'O', 'S', '?'], 'E', '🌹', ['E', 'A', 'O', 'Y']),
            _wf('CUBE', ['C', '?', 'B', 'E'], 'U', '🧊', ['U', 'O', 'A', 'I']),
          ],
          bubbleChallenges: [
            _bb('ONE', 'Bone', 'Magic e o_e (Bone)', 'ONE,UBE,IKE,AKE'),
            _bb('UBE', 'Cube', 'Magic e u_e (Cube)', 'UBE,ONE,OSE,ITE'),
          ],
        ),
        _makeUnit(
          level: 3,
          unit: 4,
          title: 'Vowel Teams • ai & ay',
          subtitle: 'Rain, Snail & Tray',
          emoji: '🌧️',
          listenStart: 9,
          listenEnd: 12,
          readStart: 9,
          readEnd: 12,
          traceStart: 2,
          traceEnd: 5,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('RAIN', 'Team ai • Rain', '🌧️'),
            _sw('SNAIL', 'Team ai • Snail', '🐌'),
            _sw('TRAY', 'Team ay • Tray', '🍽️'),
          ],
          wordFoxPuzzles: [
            _wf('RAIN', ['R', '?', 'N'], 'AI', '🌧️', ['AI', 'EE', 'OA', 'AY']),
            _wf('TRAY', ['T', 'R', '?'], 'AY', '🍽️', ['AY', 'AI', 'EE', 'OY']),
          ],
          bubbleChallenges: [
            _bb('AI', 'Rain', 'AI sound (Rain)', 'AI,EE,OA,UE'),
            _bb('AY', 'Tray', 'AY sound (Tray)', 'AY,EE,OW,OY'),
          ],
        ),
        _makeUnit(
          level: 3,
          unit: 5,
          title: 'Long e • ee, ea & ey',
          subtitle: 'Bee, Leaf & Key',
          emoji: '🐝',
          listenStart: 12,
          listenEnd: 15,
          readStart: 12,
          readEnd: 15,
          traceStart: 0,
          traceEnd: 3,
          featuredGameIndex: 1,
          speakingWords: [
            _sw('BEE', 'Team ee • Bee', '🐝'),
            _sw('LEAF', 'Team ea • Leaf', '🍃'),
            _sw('KEY', 'Team ey • Key', '🗝️'),
          ],
          wordFoxPuzzles: [
            _wf('BEE', ['B', '?'], 'EE', '🐝', ['EE', 'AI', 'OA', 'OO']),
            _wf('LEAF', ['L', '?', 'F'], 'EA', '🍃', ['EA', 'OA', 'AI', 'UI']),
          ],
          bubbleChallenges: [
            _bb('EE', 'Bee', 'EE sound (Bee)', 'EE,EA,AI,OA'),
            _bb('EA', 'Leaf', 'EA sound (Leaf)', 'EA,EE,OA,UI'),
          ],
        ),
        _makeUnit(
          level: 3,
          unit: 6,
          title: 'Long i • igh, ie & -y',
          subtitle: 'Light, Pie & Fly',
          emoji: '💡',
          listenStart: 15,
          listenEnd: 18,
          readStart: 15,
          readEnd: 18,
          traceStart: 3,
          traceEnd: 5,
          featuredGameIndex: 1,
          speakingWords: [
            _sw('LIGHT', 'Long i • Light', '💡'),
            _sw('PIE', 'Long i • Pie', '🥧'),
            _sw('FLY', 'Long i • Fly', '🪰'),
          ],
          wordFoxPuzzles: [
            _wf('LIGHT', ['L', '?', 'T'], 'IGH', '💡', ['IGH', 'AI', 'EA', 'OA']),
            _wf('PIE', ['P', '?'], 'IE', '🥧', ['IE', 'EE', 'OA', 'UE']),
          ],
          bubbleChallenges: [
            _bb('IGH', 'Light', 'IGH sound (Light)', 'IGH,AI,EE,OO'),
            _bb('IE', 'Pie', 'IE sound (Pie)', 'IE,EA,OA,UE'),
          ],
        ),
        _makeUnit(
          level: 3,
          unit: 7,
          title: 'Long o • oa & ow',
          subtitle: 'Boat, Goat & Snow',
          emoji: '⛵',
          listenStart: 18,
          listenEnd: 21,
          readStart: 18,
          readEnd: 21,
          traceStart: 0,
          traceEnd: 3,
          featuredGameIndex: 1,
          speakingWords: [
            _sw('BOAT', 'Team oa • Boat', '⛵'),
            _sw('GOAT', 'Team oa • Goat', '🐐'),
            _sw('SNOW', 'Team ow • Snow', '❄️'),
          ],
          wordFoxPuzzles: [
            _wf('BOAT', ['B', '?', 'T'], 'OA', '⛵', ['OA', 'OW', 'AI', 'EE']),
            _wf('SNOW', ['S', 'N', '?'], 'OW', '❄️', ['OW', 'OA', 'OO', 'EW']),
          ],
          bubbleChallenges: [
            _bb('OA', 'Boat', 'OA sound (Boat)', 'OA,EE,AI,IE'),
            _bb('OW', 'Snow', 'OW sound (Snow)', 'OW,OA,OO,AI'),
          ],
        ),
        _makeUnit(
          level: 3,
          unit: 8,
          title: 'Long u • ue, ui & oo',
          subtitle: 'Blue, Juice & Moon',
          emoji: '🌙',
          listenStart: 21,
          listenEnd: 24,
          readStart: 21,
          readEnd: 24,
          traceStart: 3,
          traceEnd: 5,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('BLUE', 'Long u • Blue', '💙'),
            _sw('JUICE', 'Team ui • Juice', '🧃'),
            _sw('MOON', 'Team oo • Moon', '🌙'),
          ],
          wordFoxPuzzles: [
            _wf('MOON', ['M', '?', 'N'], 'OO', '🌙', ['OO', 'EA', 'AI', 'OA']),
            _wf('BLUE', ['B', 'L', '?'], 'UE', '💙', ['UE', 'OO', 'EE', 'AI']),
          ],
          bubbleChallenges: [
            _bb('OO', 'Moon', 'OO sound (Moon)', 'OO,OA,EE,AI'),
            _bb('UE', 'Blue', 'UE sound (Blue)', 'UE,UI,OO,OA'),
          ],
        ),
      ];

  // ===========================================================================
  // LEVEL 4: CONSONANT BLENDS & DIGRAPHS (8 UNITS)
  // ===========================================================================
  static List<KidsUnitSpec> _buildLevel4() => [
        _makeUnit(
          level: 4,
          unit: 1,
          title: 'L-Blends • bl, cl, fl',
          subtitle: 'Blanket, Clock & Flag',
          emoji: '⏰',
          listenStart: 0,
          listenEnd: 3,
          readStart: 0,
          readEnd: 3,
          traceStart: 0,
          traceEnd: 2,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('BLANKET', 'L-Blend bl • Blanket', '🛏️'),
            _sw('CLOCK', 'L-Blend cl • Clock', '⏰'),
            _sw('FLAG', 'L-Blend fl • Flag', '🚩'),
          ],
          wordFoxPuzzles: [
            _wf('CLOCK', ['?', 'O', 'C', 'K'], 'CL', '⏰', ['CL', 'BL', 'FL', 'CR']),
            _wf('FLAG', ['?', 'A', 'G'], 'FL', '🚩', ['FL', 'CL', 'BL', 'FR']),
          ],
          bubbleChallenges: [
            _bb('CL', 'Clock', 'CL blend (Clock)', 'CL,BL,FL,GL'),
            _bb('FL', 'Flag', 'FL blend (Flag)', 'FL,CL,BL,FR'),
          ],
        ),
        _makeUnit(
          level: 4,
          unit: 2,
          title: 'R-Blends • br, cr, dr',
          subtitle: 'Bread, Crab & Drum',
          emoji: '🦀',
          listenStart: 3,
          listenEnd: 6,
          readStart: 3,
          readEnd: 6,
          traceStart: 2,
          traceEnd: 4,
          featuredGameIndex: 1,
          speakingWords: [
            _sw('BREAD', 'R-Blend br • Bread', '🍞'),
            _sw('CRAB', 'R-Blend cr • Crab', '🦀'),
            _sw('DRUM', 'R-Blend dr • Drum', '🥁'),
          ],
          wordFoxPuzzles: [
            _wf('DRUM', ['?', 'U', 'M'], 'DR', '🥁', ['DR', 'BR', 'CR', 'FR']),
            _wf('FROG', ['?', 'O', 'G'], 'FR', '🐸', ['FR', 'FL', 'GR', 'TR']),
          ],
          bubbleChallenges: [
            _bb('DR', 'Drum', 'DR blend (Drum)', 'DR,BR,CR,FR'),
            _bb('FR', 'Frog', 'FR blend (Frog)', 'FR,FL,DR,GR'),
          ],
        ),
        _makeUnit(
          level: 4,
          unit: 3,
          title: 'S-Blends • sn, sp, st',
          subtitle: 'Snail, Spoon & Star',
          emoji: '⭐',
          listenStart: 6,
          listenEnd: 9,
          readStart: 6,
          readEnd: 9,
          traceStart: 0,
          traceEnd: 2,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('SNAIL', 'S-Blend sn • Snail', '🐌'),
            _sw('SPOON', 'S-Blend sp • Spoon', '🥄'),
            _sw('STAR', 'S-Blend st • Star', '⭐'),
          ],
          wordFoxPuzzles: [
            _wf('STAR', ['?', 'A', 'R'], 'ST', '⭐', ['ST', 'SP', 'SN', 'SW']),
            _wf('SPOON', ['?', 'O', 'O', 'N'], 'SP', '🥄', ['SP', 'ST', 'SN', 'SM']),
          ],
          bubbleChallenges: [
            _bb('ST', 'Star', 'ST blend (Star)', 'ST,SP,SN,SW'),
            _bb('SP', 'Spoon', 'SP blend (Spoon)', 'SP,ST,SN,SK'),
          ],
        ),
        _makeUnit(
          level: 4,
          unit: 4,
          title: 'Digraphs • ch & sh',
          subtitle: 'Chair, Watch & Sheep',
          emoji: '🐑',
          listenStart: 9,
          listenEnd: 12,
          readStart: 9,
          readEnd: 12,
          traceStart: 2,
          traceEnd: 4,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('CHAIR', 'Digraph ch • Chair', '🪑'),
            _sw('WATCH', 'Digraph tch • Watch', '⌚'),
            _sw('SHEEP', 'Digraph sh • Sheep', '🐑'),
          ],
          wordFoxPuzzles: [
            _wf('SHIP', ['?', 'I', 'P'], 'SH', '🚢', ['SH', 'CH', 'TH', 'WH']),
            _wf('CHICK', ['?', 'I', 'C', 'K'], 'CH', '🐥', ['CH', 'SH', 'TH', 'PH']),
          ],
          bubbleChallenges: [
            _bb('SH', 'Ship', 'SH sound (Ship)', 'SH,CH,TH,WH'),
            _bb('CH', 'Chick', 'CH sound (Chick)', 'CH,SH,TH,PH'),
          ],
        ),
        _makeUnit(
          level: 4,
          unit: 5,
          title: 'Digraphs • th, wh & ph',
          subtitle: 'Three, Whale & Phone',
          emoji: '🐋',
          listenStart: 12,
          listenEnd: 15,
          readStart: 12,
          readEnd: 15,
          traceStart: 0,
          traceEnd: 2,
          featuredGameIndex: 1,
          speakingWords: [
            _sw('THREE', 'Digraph th • Three', '3️⃣'),
            _sw('WHALE', 'Digraph wh • Whale', '🐋'),
            _sw('PHONE', 'Digraph ph • Phone', '📱'),
          ],
          wordFoxPuzzles: [
            _wf('WHALE', ['?', 'A', 'L', 'E'], 'WH', '🐋', ['WH', 'TH', 'SH', 'PH']),
            _wf('THREE', ['?', 'R', 'E', 'E'], 'TH', '3️⃣', ['TH', 'WH', 'CH', 'SH']),
          ],
          bubbleChallenges: [
            _bb('TH', 'Three', 'TH sound (Three)', 'TH,WH,SH,CH'),
            _bb('WH', 'Whale', 'WH sound (Whale)', 'WH,TH,PH,SH'),
          ],
        ),
        _makeUnit(
          level: 4,
          unit: 6,
          title: 'Silent Pairs • kn, wr, mb',
          subtitle: 'Knight, Wreath & Lamb',
          emoji: '🛡️',
          listenStart: 15,
          listenEnd: 18,
          readStart: 15,
          readEnd: 18,
          traceStart: 2,
          traceEnd: 4,
          featuredGameIndex: 1,
          speakingWords: [
            _sw('KNIGHT', 'Silent k • Knight', '🛡️'),
            _sw('WREATH', 'Silent w • Wreath', '🎀'),
            _sw('LAMB', 'Silent b • Lamb', '🐑'),
          ],
          wordFoxPuzzles: [
            _wf('DUCK', ['D', 'U', '?'], 'CK', '🦆', ['CK', 'SH', 'CH', 'TH']),
            _wf('KNIGHT', ['?', 'I', 'G', 'H', 'T'], 'KN', '🛡️', ['KN', 'WR', 'CK', 'QU']),
          ],
          bubbleChallenges: [
            _bb('KN', 'Knight', 'KN silent k (Knight)', 'KN,WR,CK,QU'),
            _bb('CK', 'Duck', 'CK sound (Duck)', 'CK,KN,CH,SH'),
          ],
        ),
        _makeUnit(
          level: 4,
          unit: 7,
          title: 'Ending Teams • nt, nk, ng',
          subtitle: 'Tent, Bank & Ring',
          emoji: '💍',
          listenStart: 18,
          listenEnd: 21,
          readStart: 18,
          readEnd: 21,
          traceStart: 0,
          traceEnd: 2,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('TENT', 'Ending nt • Tent', '⛺'),
            _sw('BANK', 'Ending nk • Bank', '🏦'),
            _sw('RING', 'Ending ng • Ring', '💍'),
          ],
          wordFoxPuzzles: [
            _wf('RING', ['R', 'I', '?'], 'NG', '💍', ['NG', 'NK', 'NT', 'ND']),
            _wf('TENT', ['T', 'E', '?'], 'NT', '⛺', ['NT', 'NK', 'NG', 'ST']),
          ],
          bubbleChallenges: [
            _bb('NG', 'Ring', '-NG sound (Ring)', 'NG,NK,NT,ND'),
            _bb('NK', 'Bank', '-NK sound (Bank)', 'NK,NG,NT,LL'),
          ],
        ),
        _makeUnit(
          level: 4,
          unit: 8,
          title: 'Final Blends & Soft c/g',
          subtitle: 'Belt, Lamp & Circus',
          emoji: '🎪',
          listenStart: 21,
          listenEnd: 24,
          readStart: 21,
          readEnd: 24,
          traceStart: 2,
          traceEnd: 4,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('BELT', 'Final lt • Belt', '👔'),
            _sw('LAMP', 'Final mp • Lamp', '💡'),
            _sw('CIRCUS', 'Soft c • Circus', '🎪'),
          ],
          wordFoxPuzzles: [
            _wf('LAMP', ['L', 'A', '?'], 'MP', '💡', ['MP', 'LT', 'SK', 'ST']),
            _wf('BELT', ['B', 'E', '?'], 'LT', '👔', ['LT', 'MP', 'ND', 'NK']),
          ],
          bubbleChallenges: [
            _bb('MP', 'Lamp', '-MP sound (Lamp)', 'MP,LT,ST,SK'),
            _bb('LT', 'Belt', '-LT sound (Belt)', 'LT,MP,ND,NT'),
          ],
        ),
      ];

  // ===========================================================================
  // LEVEL 5: ADVANCED PHONICS & STORY COMPREHENSION (8 UNITS)
  // ===========================================================================
  static List<KidsUnitSpec> _buildLevel5() => [
        _makeUnit(
          level: 5,
          unit: 1,
          title: 'Bossy R • ar & or',
          subtitle: 'Car, Horse & Farm',
          emoji: '🐴',
          listenStart: 0,
          listenEnd: 3,
          readStart: 0,
          readEnd: 3,
          traceStart: 0,
          traceEnd: 2,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('CAR', 'Bossy R ar • Car', '🚗'),
            _sw('HORSE', 'Bossy R or • Horse', '🐴'),
            _sw('FARM', 'Bossy R ar • Farm', '🚜'),
          ],
          wordFoxPuzzles: [
            _wf('CAR', ['C', '?'], 'AR', '🚗', ['AR', 'OR', 'ER', 'IR']),
            _wf('CORN', ['C', '?', 'N'], 'OR', '🌽', ['OR', 'AR', 'IR', 'UR']),
          ],
          bubbleChallenges: [
            _bb('AR', 'Car', 'AR sound (Car)', 'AR,OR,ER,IR'),
            _bb('OR', 'Horse', 'OR sound (Horse)', 'OR,AR,UR,OI'),
          ],
        ),
        _makeUnit(
          level: 5,
          unit: 2,
          title: 'Bossy R • er, ir & ur',
          subtitle: 'Bird, Turtle & Nurse',
          emoji: '🐦',
          listenStart: 3,
          listenEnd: 6,
          readStart: 3,
          readEnd: 6,
          traceStart: 1,
          traceEnd: 3,
          featuredGameIndex: 1,
          speakingWords: [
            _sw('BIRD', 'Bossy R ir • Bird', '🐦'),
            _sw('TURTLE', 'Bossy R ur • Turtle', '🐢'),
            _sw('NURSE', 'Bossy R ur • Nurse', '🩺'),
          ],
          wordFoxPuzzles: [
            _wf('BIRD', ['B', '?', 'D'], 'IR', '🐦', ['IR', 'AR', 'OR', 'OO']),
            _wf('NURSE', ['N', '?', 'S', 'E'], 'UR', '🩺', ['UR', 'IR', 'ER', 'AR']),
          ],
          bubbleChallenges: [
            _bb('IR', 'Bird', 'IR sound (Bird)', 'IR,AR,OR,OU'),
            _bb('UR', 'Turtle', 'UR sound (Turtle)', 'UR,IR,ER,OR'),
          ],
        ),
        _makeUnit(
          level: 5,
          unit: 3,
          title: 'Diphthongs • oi & oy',
          subtitle: 'Coin, Toy & Royal',
          emoji: '🪙',
          listenStart: 6,
          listenEnd: 9,
          readStart: 6,
          readEnd: 9,
          traceStart: 0,
          traceEnd: 2,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('COIN', 'Diphthong oi • Coin', '🪙'),
            _sw('TOY', 'Diphthong oy • Toy', '🧸'),
            _sw('ROYAL', 'Diphthong oy • Royal', '👑'),
          ],
          wordFoxPuzzles: [
            _wf('COIN', ['C', '?', 'N'], 'OI', '🪙', ['OI', 'OY', 'OU', 'OW']),
            _wf('TOY', ['T', '?'], 'OY', '🧸', ['OY', 'OI', 'OW', 'AW']),
          ],
          bubbleChallenges: [
            _bb('OI', 'Coin', 'OI sound (Coin)', 'OI,OY,OU,AR'),
            _bb('OY', 'Toy', 'OY sound (Toy)', 'OY,OI,OW,AW'),
          ],
        ),
        _makeUnit(
          level: 5,
          unit: 4,
          title: 'Diphthongs • ou & ow',
          subtitle: 'House, Owl & Cloud',
          emoji: '🦉',
          listenStart: 9,
          listenEnd: 12,
          readStart: 9,
          readEnd: 12,
          traceStart: 1,
          traceEnd: 3,
          featuredGameIndex: 1,
          speakingWords: [
            _sw('HOUSE', 'Diphthong ou • House', '🏠'),
            _sw('OWL', 'Diphthong ow • Owl', '🦉'),
            _sw('CLOUD', 'Diphthong ou • Cloud', '☁️'),
          ],
          wordFoxPuzzles: [
            _wf('CLOUD', ['C', 'L', '?', 'D'], 'OU', '☁️', ['OU', 'OI', 'OW', 'OO']),
            _wf('OWL', ['?', 'L'], 'OW', '🦉', ['OW', 'OU', 'AW', 'OI']),
          ],
          bubbleChallenges: [
            _bb('OU', 'Cloud', 'OU sound (Cloud)', 'OU,OI,OY,AU'),
            _bb('OW', 'Owl', 'OW sound (Owl)', 'OW,OI,AW,ER'),
          ],
        ),
        _makeUnit(
          level: 5,
          unit: 5,
          title: 'Variant Vowels • oo, aw',
          subtitle: 'Book, Saw & Straw',
          emoji: '📖',
          listenStart: 12,
          listenEnd: 15,
          readStart: 12,
          readEnd: 15,
          traceStart: 0,
          traceEnd: 2,
          featuredGameIndex: 1,
          speakingWords: [
            _sw('BOOK', 'Short oo • Book', '📖'),
            _sw('SAW', 'Team aw • Saw', '🪚'),
            _sw('STRAW', 'Team aw • Straw', '🥤'),
          ],
          wordFoxPuzzles: [
            _wf('SPOON', ['S', 'P', '?', 'N'], 'OO', '🥄', ['OO', 'OU', 'AW', 'AR']),
            _wf('STRAW', ['S', 'T', 'R', '?'], 'AW', '🥤', ['AW', 'AU', 'OO', 'OW']),
          ],
          bubbleChallenges: [
            _bb('OO', 'Book', 'OO sound (Book)', 'OO,AW,OU,AR'),
            _bb('AW', 'Straw', 'AW sound (Straw)', 'AW,AU,OO,OW'),
          ],
        ),
        _makeUnit(
          level: 5,
          unit: 6,
          title: 'Soft c & Soft g',
          subtitle: 'City, Pencil & Bridge',
          emoji: '🌉',
          listenStart: 15,
          listenEnd: 18,
          readStart: 15,
          readEnd: 18,
          traceStart: 1,
          traceEnd: 3,
          featuredGameIndex: 1,
          speakingWords: [
            _sw('CITY', 'Soft c • City', '🏙️'),
            _sw('PENCIL', 'Soft c • Pencil', '✏️'),
            _sw('BRIDGE', 'Soft g • Bridge', '🌉'),
          ],
          wordFoxPuzzles: [
            _wf('CITY', ['?', 'I', 'T', 'Y'], 'C', '🏙️', ['C', 'S', 'G', 'J']),
            _wf('BRIDGE', ['B', 'R', 'I', '?'], 'DGE', '🌉', ['DGE', 'GE', 'JE', 'CH']),
          ],
          bubbleChallenges: [
            _bb('CI', 'City', 'Soft C (City)', 'CI,GE,DGE,CE'),
            _bb('DGE', 'Bridge', 'Soft G -DGE (Bridge)', 'DGE,CI,CE,AR'),
          ],
        ),
        _makeUnit(
          level: 5,
          unit: 7,
          title: 'Silent & Tricky Letters',
          subtitle: 'Wrap, Comb & Ghost',
          emoji: '👻',
          listenStart: 18,
          listenEnd: 21,
          readStart: 18,
          readEnd: 21,
          traceStart: 0,
          traceEnd: 2,
          featuredGameIndex: 1,
          speakingWords: [
            _sw('WRAP', 'Silent w • Wrap', '🎁'),
            _sw('COMB', 'Silent b • Comb', '🪮'),
            _sw('GHOST', 'Silent h • Ghost', '👻'),
          ],
          wordFoxPuzzles: [
            _wf('WRAP', ['?', 'A', 'P'], 'WR', '🎁', ['WR', 'KN', 'MB', 'GH']),
            _wf('COMB', ['C', 'O', '?'], 'MB', '🪮', ['MB', 'WR', 'KN', 'GH']),
          ],
          bubbleChallenges: [
            _bb('WR', 'Wrap', 'WR silent w (Wrap)', 'WR,MB,KN,GH'),
            _bb('MB', 'Comb', 'MB silent b (Comb)', 'MB,WR,KN,GH'),
          ],
        ),
        _makeUnit(
          level: 5,
          unit: 8,
          title: 'Master Stories Finale',
          subtitle: 'Farm, Toy Town & Castle',
          emoji: '🏰',
          listenStart: 21,
          listenEnd: 24,
          readStart: 21,
          readEnd: 24,
          traceStart: 1,
          traceEnd: 3,
          featuredGameIndex: 0,
          speakingWords: [
            _sw('HORSE', 'Story 1 • Farm Horse', '🐴'),
            _sw('TOY', 'Story 2 • Toy Town', '🧸'),
            _sw('KNIGHT', 'Story 3 • Castle Knight', '🛡️'),
          ],
          wordFoxPuzzles: [
            _wf('FORK', ['F', '?', 'K'], 'OR', '🍴', ['OR', 'AR', 'IR', 'UR']),
            _wf('STAR', ['S', 'T', '?'], 'AR', '⭐', ['AR', 'OR', 'OO', 'OU']),
          ],
          bubbleChallenges: [
            _bb('AR', 'Star', 'Review AR (Star)', 'AR,OR,OI,OU'),
            _bb('OY', 'Toy', 'Review OY (Toy)', 'OY,OW,AR,IR'),
          ],
        ),
      ];

  static UnitMediaDefault defaultMediaFor(KidsUnitSpec unit) {
    const themes = [
      NatureSceneTheme.sunnyMeadow,
      NatureSceneTheme.coralLagoon,
      NatureSceneTheme.rainbowForest,
      NatureSceneTheme.mountainSunrise,
      NatureSceneTheme.starlightRiver,
    ];
    final scene = themes[(unit.levelNumber + unit.unitNumber) % themes.length];
    final words = unit.speakingWords
        .map((w) => (w['word'] ?? '').trim())
        .where((w) => w.isNotEmpty)
        .toList();
    final sampleLine = words.isEmpty
        ? 'Sing and learn every letter bright'
        : 'Sing with me: ${words.take(4).join(', ')}!';
    return UnitMediaDefault(
      songTitle: '${unit.title} Melody ${unit.badgeEmoji}',
      scene: scene,
      lyrics: [
        'Welcome to Unit ${unit.unitNumber}: ${unit.title}!',
        sampleLine,
        'Look at the sky, clap your hands and play,',
        'Learning ${unit.subtitle} every sunny day!',
      ],
    );
  }
}
