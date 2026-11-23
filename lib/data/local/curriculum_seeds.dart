import 'dart:convert';
import '../models/exercise_model.dart';

class CurriculumSeeds {
  static List<ExerciseModel> generateAllExercises() {
    final now = DateTime.now().toUtc().toIso8601String();
    final List<ExerciseModel> exercises = [];

    // =========================================================================
    // KIDS TRACK: LEVEL 1 — THE COMPLETE ALPHABET ADVENTURE (A–Z) [UNITS 1–8]
    // Pedagogy: 1. Letter & Phonics sound -> 2. Identify letter shape -> 
    // 3. Words & Real illustrations from PDF -> 4. Paper Tracing -> 5. Speaking
    // =========================================================================
    const lvl1 = 'kids_lvl_1';

    // 1. Listening Exercises (Step 1: Letters First! Listen to phonics sound & choose letter shape)
    final listeningData = [
      // Unit 1: Aa, Bb, Cc
      {'prompt': 'Listen to the sound /æ/ "a": Which letter is this?', 'audio': 'A', 'ans': 'A', 'opts': ['A', 'B', 'C', 'D']},
      {'prompt': 'Listen to the sound /b/ "buh": Which letter is this?', 'audio': 'B', 'ans': 'B', 'opts': ['A', 'B', 'C', 'D']},
      {'prompt': 'Listen to the sound /k/ "kuh": Which letter is this?', 'audio': 'C', 'ans': 'C', 'opts': ['C', 'A', 'B', 'D']},

      // Unit 2: Dd, Ee, Ff
      {'prompt': 'Listen to the sound /d/ "duh": Which letter is this?', 'audio': 'D', 'ans': 'D', 'opts': ['D', 'E', 'F', 'B']},
      {'prompt': 'Listen to the sound /ɛ/ "eh": Which letter is this?', 'audio': 'E', 'ans': 'E', 'opts': ['E', 'D', 'F', 'A']},
      {'prompt': 'Listen to the sound /f/ "fff": Which letter is this?', 'audio': 'F', 'ans': 'F', 'opts': ['F', 'D', 'E', 'C']},

      // Unit 3: Gg, Hh, Ii
      {'prompt': 'Listen to the sound /g/ "guh": Which letter is this?', 'audio': 'G', 'ans': 'G', 'opts': ['G', 'H', 'I', 'J']},
      {'prompt': 'Listen to the sound /h/ "huh": Which letter is this?', 'audio': 'H', 'ans': 'H', 'opts': ['H', 'G', 'I', 'F']},
      {'prompt': 'Listen to the sound /ɪ/ "ih": Which letter is this?', 'audio': 'I', 'ans': 'I', 'opts': ['I', 'H', 'G', 'E']},

      // Unit 4: Jj, Kk, Ll
      {'prompt': 'Listen to the sound /dʒ/ "juh": Which letter is this?', 'audio': 'J', 'ans': 'J', 'opts': ['J', 'K', 'L', 'I']},
      {'prompt': 'Listen to the sound /k/ "kuh": Which letter is this?', 'audio': 'K', 'ans': 'K', 'opts': ['K', 'J', 'L', 'C']},
      {'prompt': 'Listen to the sound /l/ "lll": Which letter is this?', 'audio': 'L', 'ans': 'L', 'opts': ['L', 'K', 'J', 'I']},

      // Unit 5: Mm, Nn, Oo
      {'prompt': 'Listen to the sound /m/ "mmm": Which letter is this?', 'audio': 'M', 'ans': 'M', 'opts': ['M', 'N', 'O', 'P']},
      {'prompt': 'Listen to the sound /n/ "nnn": Which letter is this?', 'audio': 'N', 'ans': 'N', 'opts': ['N', 'M', 'O', 'H']},
      {'prompt': 'Listen to the sound /ɒ/ "ah": Which letter is this?', 'audio': 'O', 'ans': 'O', 'opts': ['O', 'N', 'M', 'Q']},

      // Unit 6: Pp, Qq, Rr
      {'prompt': 'Listen to the sound /p/ "puh": Which letter is this?', 'audio': 'P', 'ans': 'P', 'opts': ['P', 'Q', 'R', 'B']},
      {'prompt': 'Listen to the sound /kw/ "kwuh": Which letter is this?', 'audio': 'Q', 'ans': 'Q', 'opts': ['Q', 'P', 'R', 'O']},
      {'prompt': 'Listen to the sound /r/ "rrr": Which letter is this?', 'audio': 'R', 'ans': 'R', 'opts': ['R', 'Q', 'P', 'K']},

      // Unit 7: Ss, Tt, Uu
      {'prompt': 'Listen to the sound /s/ "sss": Which letter is this?', 'audio': 'S', 'ans': 'S', 'opts': ['S', 'T', 'U', 'C']},
      {'prompt': 'Listen to the sound /t/ "tuh": Which letter is this?', 'audio': 'T', 'ans': 'T', 'opts': ['T', 'S', 'U', 'D']},
      {'prompt': 'Listen to the sound /ʌ/ "uh": Which letter is this?', 'audio': 'U', 'ans': 'U', 'opts': ['U', 'T', 'S', 'V']},

      // Unit 8: Vv, Ww, Xx, Yy, Zz
      {'prompt': 'Listen to the sound /v/ "vvv": Which letter is this?', 'audio': 'V', 'ans': 'V', 'opts': ['V', 'W', 'Y', 'Z']},
      {'prompt': 'Listen to the sound /w/ "wuh": Which letter is this?', 'audio': 'W', 'ans': 'W', 'opts': ['W', 'V', 'Y', 'Z']},
      {'prompt': 'Listen to the sound /ks/ "ks": Which letter is this?', 'audio': 'X', 'ans': 'X', 'opts': ['X', 'W', 'Y', 'Z']},
      {'prompt': 'Listen to the sound /j/ "yuh": Which letter is this?', 'audio': 'Y', 'ans': 'Y', 'opts': ['Y', 'W', 'V', 'Z']},
      {'prompt': 'Listen to the sound /z/ "zzz": Which letter is this?', 'audio': 'Z', 'ans': 'Z', 'opts': ['Z', 'Y', 'W', 'V']},
    ];

    for (int i = 0; i < listeningData.length; i++) {
      final item = listeningData[i];
      exercises.add(ExerciseModel(
        id: '${lvl1}_listening_${i + 1}',
        levelId: lvl1,
        skill: 'listening',
        type: 'audio_choice',
        promptText: item['prompt'] as String,
        audioText: item['audio'] as String,
        optionsJson: jsonEncode(item['opts']),
        correctAnswer: item['ans'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // 2. Reading Exercises (Step 2: Words & Real PDF Illustrations!)
    final readingData = [
      // Unit 1: Words for A, B, C
      {'prompt': 'Which word starts with letter A? /æ/', 'audio': 'Apple', 'ans': 'Apple', 'opts': ['Apple', 'Bear', 'Cat', 'Dog']},
      {'prompt': 'Which friend starts with letter B? /b/', 'audio': 'Bear', 'ans': 'Bear', 'opts': ['Bear', 'Car', 'Duck', 'Frog']},
      {'prompt': 'Which pet starts with letter C? /k/', 'audio': 'Cat', 'ans': 'Cat', 'opts': ['Cat', 'Ball', 'Apple', 'Fish']},
      {'prompt': 'Circle the First Letter:\n___pple', 'audio': 'Apple', 'ans': 'A', 'opts': ['A', 'B', 'C']},
      {'prompt': 'Circle the First Letter:\n___ear', 'audio': 'Bear', 'ans': 'B', 'opts': ['A', 'B', 'C']},
      {'prompt': 'Circle the First Letter:\n___ar', 'audio': 'Car', 'ans': 'C', 'opts': ['A', 'B', 'C']},

      // Unit 2: Words for D, E, F
      {'prompt': 'Which playful friend starts with letter D? /d/', 'audio': 'Dog', 'ans': 'Dog', 'opts': ['Dog', 'Goat', 'Horse', 'Nest']},
      {'prompt': 'Which big friend starts with letter E? /ɛ/', 'audio': 'Elephant', 'ans': 'Elephant', 'opts': ['Elephant', 'Fish', 'Cat', 'Bear']},
      {'prompt': 'Which swimmer starts with letter F? /f/', 'audio': 'Fish', 'ans': 'Fish', 'opts': ['Fish', 'Duck', 'Frog', 'Dog']},
      {'prompt': 'Circle the First Letter:\n___uck', 'audio': 'Duck', 'ans': 'D', 'opts': ['D', 'E', 'F']},
      {'prompt': 'Circle the First Letter:\n___gg', 'audio': 'Egg', 'ans': 'E', 'opts': ['D', 'E', 'F']},
      {'prompt': 'Circle the First Letter:\n___rog', 'audio': 'Frog', 'ans': 'F', 'opts': ['D', 'E', 'F']},

      // Unit 3: Words for G, H, I
      {'prompt': 'Which gift starts with letter G? /g/', 'audio': 'Gift', 'ans': 'Gift', 'opts': ['Gift', 'Hat', 'Horse', 'Igloo']},
      {'prompt': 'Which galloping friend starts with letter H? /h/', 'audio': 'Horse', 'ans': 'Horse', 'opts': ['Horse', 'House', 'Goat', 'Jam']},
      {'prompt': 'Which cool home starts with letter I? /ɪ/', 'audio': 'Igloo', 'ans': 'Igloo', 'opts': ['Igloo', 'Hat', 'Gift', 'Key']},
      {'prompt': 'Circle the First Letter:\n___oat', 'audio': 'Goat', 'ans': 'G', 'opts': ['G', 'H', 'I']},
      {'prompt': 'Circle the First Letter:\n___ouse', 'audio': 'House', 'ans': 'H', 'opts': ['G', 'H', 'I']},
      {'prompt': 'Circle the First Letter:\n___gloo', 'audio': 'Igloo', 'ans': 'I', 'opts': ['G', 'H', 'I']},

      // Unit 4: Words for J, K, L
      {'prompt': 'Which sweet treat starts with letter J? /dʒ/', 'audio': 'Jam', 'ans': 'Jam', 'opts': ['Jam', 'Key', 'Kite', 'Lion']},
      {'prompt': 'Which golden helper starts with letter K? /k/', 'audio': 'Key', 'ans': 'Key', 'opts': ['Key', 'Kite', 'Lion', 'Moon']},
      {'prompt': 'Which jungle king starts with letter L? /l/', 'audio': 'Lion', 'ans': 'Lion', 'opts': ['Lion', 'Jet', 'Jam', 'Kangaroo']},
      {'prompt': 'Circle the First Letter:\n___et', 'audio': 'Jet', 'ans': 'J', 'opts': ['J', 'K', 'L']},
      {'prompt': 'Circle the First Letter:\n___angaroo', 'audio': 'Kangaroo', 'ans': 'K', 'opts': ['J', 'K', 'L']},
      {'prompt': 'Circle the First Letter:\n___ion', 'audio': 'Lion', 'ans': 'L', 'opts': ['J', 'K', 'L']},

      // Unit 5: Words for M, N, O
      {'prompt': 'Which cheeky friend starts with letter M? /m/', 'audio': 'Monkey', 'ans': 'Monkey', 'opts': ['Monkey', 'Moon', 'Nest', 'Nut']},
      {'prompt': 'Which cozy bird home starts with letter N? /n/', 'audio': 'Nest', 'ans': 'Nest', 'opts': ['Nest', 'Nut', 'Octopus', 'Moon']},
      {'prompt': 'Which sea friend starts with letter O? /ɒ/', 'audio': 'Octopus', 'ans': 'Octopus', 'opts': ['Octopus', 'Ostrich', 'Panda', 'Robot']},
      {'prompt': 'Circle the First Letter:\n___oon', 'audio': 'Moon', 'ans': 'M', 'opts': ['M', 'N', 'O']},
      {'prompt': 'Circle the First Letter:\n___ut', 'audio': 'Nut', 'ans': 'N', 'opts': ['M', 'N', 'O']},
      {'prompt': 'Circle the First Letter:\n___strich', 'audio': 'Ostrich', 'ans': 'O', 'opts': ['M', 'N', 'O']},

      // Unit 6: Words for P, Q, R
      {'prompt': 'Which cute bear starts with letter P? /p/', 'audio': 'Panda', 'ans': 'Panda', 'opts': ['Panda', 'Peach', 'Queen', 'Robot']},
      {'prompt': 'Who wears a royal crown with letter Q? /kw/', 'audio': 'Queen', 'ans': 'Queen', 'opts': ['Queen', 'Quilt', 'Rabbit', 'Robot']},
      {'prompt': 'Which clever metal friend starts with letter R? /r/', 'audio': 'Robot', 'ans': 'Robot', 'opts': ['Robot', 'Rabbit', 'Sun', 'Tiger']},
      {'prompt': 'Circle the First Letter:\n___each', 'audio': 'Peach', 'ans': 'P', 'opts': ['P', 'Q', 'R']},
      {'prompt': 'Circle the First Letter:\n___uilt', 'audio': 'Quilt', 'ans': 'Q', 'opts': ['P', 'Q', 'R']},
      {'prompt': 'Circle the First Letter:\n___abbit', 'audio': 'Rabbit', 'ans': 'R', 'opts': ['P', 'Q', 'R']},

      // Unit 7: Words for S, T, U
      {'prompt': 'Which bright sky friend starts with letter S? /s/', 'audio': 'Sun', 'ans': 'Sun', 'opts': ['Sun', 'Seal', 'Tiger', 'Turtle']},
      {'prompt': 'Which striped wild friend starts with letter T? /t/', 'audio': 'Tiger', 'ans': 'Tiger', 'opts': ['Tiger', 'Tent', 'Turtle', 'Umbrella']},
      {'prompt': 'Which rainy day helper starts with letter U? /ʌ/', 'audio': 'Umbrella', 'ans': 'Umbrella', 'opts': ['Umbrella', 'Turtle', 'Tiger', 'Tent']},
      {'prompt': 'Circle the First Letter:\n___eal', 'audio': 'Seal', 'ans': 'S', 'opts': ['S', 'T', 'U']},
      {'prompt': 'Circle the First Letter:\n___urtle', 'audio': 'Turtle', 'ans': 'T', 'opts': ['S', 'T', 'U']},
      {'prompt': 'Circle the First Letter:\n___mbrella', 'audio': 'Umbrella', 'ans': 'U', 'opts': ['S', 'T', 'U']},

      // Unit 8: Words for V, W, X, Y, Z
      {'prompt': 'Which vehicle starts with letter V? /v/', 'audio': 'Van', 'ans': 'Van', 'opts': ['Van', 'Violin', 'Watch', 'Yo-yo']},
      {'prompt': 'Which wrist clock starts with letter W? /w/', 'audio': 'Watch', 'ans': 'Watch', 'opts': ['Watch', 'Yo-yo', 'Zebra', 'Van']},
      {'prompt': 'Which musical instrument starts with letter X? /ks/', 'audio': 'Xylophone', 'ans': 'Xylophone', 'opts': ['Xylophone', 'Violin', 'Watch', 'Yo-yo']},
      {'prompt': 'Which fun toy starts with letter Y? /j/', 'audio': 'Yo-yo', 'ans': 'Yo-yo', 'opts': ['Yo-yo', 'Watch', 'Violin', 'Zebra']},
      {'prompt': 'Which striped animal starts with letter Z? /z/', 'audio': 'Zebra', 'ans': 'Zebra', 'opts': ['Zebra', 'Yo-yo', 'Watch', 'Van']},
    ];

    for (int i = 0; i < readingData.length; i++) {
      final item = readingData[i];
      exercises.add(ExerciseModel(
        id: '${lvl1}_reading_${i + 1}',
        levelId: lvl1,
        skill: 'reading',
        type: 'passage_quiz',
        promptText: item['prompt'] as String,
        audioText: item['audio'] as String,
        optionsJson: jsonEncode(item['opts']),
        correctAnswer: item['ans'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // 3. Speaking Exercises (Phonics Read-Aloud Sentences from PDF Units 1–8)
    final speakingData = [
      {'prompt': 'Read aloud clearly: "A is for Apple. An ant eats a red apple."', 'audio': 'Apple', 'ans': 'A is for Apple. An ant eats a red apple.'},
      {'prompt': 'Say the sentence: "B is for Bear. The big bear kicks a ball."', 'audio': 'Bear', 'ans': 'B is for Bear. The big bear kicks a ball.'},
      {'prompt': 'Pronounce clearly: "C is for Cat. The cute cat rides in a car."', 'audio': 'Cat', 'ans': 'C is for Cat. The cute cat rides in a car.'},
      {'prompt': 'Say the sentence: "D is for Dog. A happy dog plays with a duck."', 'audio': 'Dog', 'ans': 'D is for Dog. A happy dog plays with a duck.'},
      {'prompt': 'Read aloud clearly: "E is for Elephant. An elephant finds an egg."', 'audio': 'Elephant', 'ans': 'E is for Elephant. An elephant finds an egg.'},
      {'prompt': 'Say aloud: "F is for Fish. A friendly fish swims with a frog."', 'audio': 'Fish', 'ans': 'F is for Fish. A friendly fish swims with a frog.'},
      {'prompt': 'Pronounce clearly: "G is for Goat. The little goat opens a gift."', 'audio': 'Gift', 'ans': 'G is for Goat. The little goat opens a gift.'},
      {'prompt': 'Say the sentence: "H is for Horse. A brown horse stands near the house."', 'audio': 'Horse', 'ans': 'H is for Horse. A brown horse stands near the house.'},
      {'prompt': 'Read aloud clearly: "I is for Igloo. An insect rests inside the igloo."', 'audio': 'Igloo', 'ans': 'I is for Igloo. An insect rests inside the igloo.'},
      {'prompt': 'Say aloud: "J is for Jam. Sweet strawberry jam flies on a jet."', 'audio': 'Jam', 'ans': 'J is for Jam. Sweet strawberry jam flies on a jet.'},
      {'prompt': 'Pronounce clearly: "K is for Key. The kangaroo holds a key and a kite."', 'audio': 'Kite', 'ans': 'K is for Key. The kangaroo holds a key and a kite.'},
      {'prompt': 'Say the sentence: "L is for Lion. The little lion likes a lemon."', 'audio': 'Lion', 'ans': 'L is for Lion. The little lion likes a lemon.'},
      {'prompt': 'Read aloud clearly: "M is for Monkey. A monkey waves at the moon."', 'audio': 'Monkey', 'ans': 'M is for Monkey. A monkey waves at the moon.'},
      {'prompt': 'Say aloud: "N is for Nest. Tiny eggs sit in a cozy nest."', 'audio': 'Nest', 'ans': 'N is for Nest. Tiny eggs sit in a cozy nest.'},
      {'prompt': 'Pronounce clearly: "O is for Octopus. An octopus smiles at an ostrich."', 'audio': 'Octopus', 'ans': 'O is for Octopus. An octopus smiles at an ostrich.'},
      {'prompt': 'Say the sentence: "P is for Panda. The polite panda picks a peach."', 'audio': 'Panda', 'ans': 'P is for Panda. The polite panda picks a peach.'},
      {'prompt': 'Read aloud clearly: "Q is for Queen. The kind queen sews a quilt."', 'audio': 'Queen', 'ans': 'Q is for Queen. The kind queen sews a quilt.'},
      {'prompt': 'Say aloud: "R is for Robot. A white rabbit waves to a robot."', 'audio': 'Robot', 'ans': 'R is for Robot. A white rabbit waves to a robot.'},
      {'prompt': 'Pronounce clearly: "S is for Sun. The warm sun shines on a seal."', 'audio': 'Sun', 'ans': 'S is for Sun. The warm sun shines on a seal.'},
      {'prompt': 'Say the sentence: "T is for Tiger. A tiny tiger camps by a tent."', 'audio': 'Tiger', 'ans': 'T is for Tiger. A tiny tiger camps by a tent.'},
      {'prompt': 'Read aloud clearly: "U is for Umbrella. Hold the umbrella in the rain."', 'audio': 'Umbrella', 'ans': 'U is for Umbrella. Hold the umbrella in the rain.'},
      {'prompt': 'Say aloud: "V is for Van. The blue van carries a violin."', 'audio': 'Van', 'ans': 'V is for Van. The blue van carries a violin.'},
      {'prompt': 'Pronounce clearly: "W is for Watch. Check your watch and drink water."', 'audio': 'Watch', 'ans': 'W is for Watch. Check your watch and drink water.'},
      {'prompt': 'Say the sentence: "Z is for Zebra. A zebra runs zigzag at the zoo."', 'audio': 'Zebra', 'ans': 'Z is for Zebra. A zebra runs zigzag at the zoo.'},
    ];

    for (int i = 0; i < speakingData.length; i++) {
      final item = speakingData[i];
      exercises.add(ExerciseModel(
        id: '${lvl1}_speaking_${i + 1}',
        levelId: lvl1,
        skill: 'speaking',
        type: 'speech_match',
        promptText: item['prompt'] as String,
        audioText: item['audio'] as String,
        optionsJson: jsonEncode([item['ans']]),
        correctAnswer: item['ans'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // 4. Writing Exercises (Paper Tracing & Word Builder)
    final writingWords = [
      {'word': 'APPLE', 'hint': 'Spell the word: APPLE'},
      {'word': 'BEAR', 'hint': 'Spell the word: BEAR'},
      {'word': 'CAT', 'hint': 'Spell the word: CAT'},
      {'word': 'DOG', 'hint': 'Spell the word: DOG'},
      {'word': 'FISH', 'hint': 'Spell the word: FISH'},
      {'word': 'GIFT', 'hint': 'Spell the word: GIFT'},
      {'word': 'LION', 'hint': 'Spell the word: LION'},
      {'word': 'MOON', 'hint': 'Spell the word: MOON'},
      {'word': 'SUN', 'hint': 'Spell the word: SUN'},
      {'word': 'ZEBRA', 'hint': 'Spell the word: ZEBRA'},
    ];

    for (int i = 0; i < writingWords.length; i++) {
      final item = writingWords[i];
      exercises.add(ExerciseModel(
        id: '${lvl1}_writing_${i + 1}',
        levelId: lvl1,
        skill: 'writing',
        type: 'word_arrange',
        promptText: item['hint'] as String,
        audioText: item['word'] as String,
        optionsJson: jsonEncode([]),
        correctAnswer: item['word'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // =========================================================================
    // KIDS TRACK: LEVEL 2 — SHORT VOWELS ADVENTURE (a, e, i, o, u) [UNITS 1–8]
    // Pedagogy: CVC Blending -> Word Families (-am, -an, -ag, etc.) ->
    // Real illustrations from PDF -> Word Tracing & Spelling -> Fluency
    // =========================================================================
    const lvl2 = 'kids_lvl_2';

    // 1. Level 2 Listening Exercises (CVC Blending & Word Families across 8 Units)
    final lvl2Listening = [
      // Unit 1: Short a (-am, -an)
      {'prompt': 'Listen to the CVC blend /æm/ "am": Which word has this sound?', 'audio': 'Ram', 'ans': 'Ram', 'opts': ['Ram', 'Bed', 'Pig', 'Sun']},
      {'prompt': 'Listen to the CVC blend /æn/ "an": Which word has this sound?', 'audio': 'Fan', 'ans': 'Fan', 'opts': ['Fan', 'Cup', 'Jet', 'Pin']},
      {'prompt': 'Listen to the short a sound /æ/: Which sweet treat is this?', 'audio': 'Jam', 'ans': 'Jam', 'opts': ['Jam', 'Pot', 'Fox', 'Net']},

      // Unit 2: Short a (-ag, -ap, -at, -ad)
      {'prompt': 'Listen to the word family /æg/ "ag": Which word has this sound?', 'audio': 'Bag', 'ans': 'Bag', 'opts': ['Bag', 'Big', 'Bug', 'Bed']},
      {'prompt': 'Listen to the word family /æp/ "ap": Which word has this sound?', 'audio': 'Cap', 'ans': 'Cap', 'opts': ['Cap', 'Cup', 'Cot', 'Cat']},
      {'prompt': 'Listen to the rhyming sound /æt/ "at": Which word matches?', 'audio': 'Bat', 'ans': 'Bat', 'opts': ['Bat', 'Bin', 'Bun', 'Bet']},

      // Unit 3: Short e (-eb, -et, -en, -ed)
      {'prompt': 'Listen to the short e sound /ɛ/: Which word matches?', 'audio': 'Web', 'ans': 'Web', 'opts': ['Web', 'Wig', 'Wax', 'Wag']},
      {'prompt': 'Listen to the word family /ɛt/ "et": Which word has this sound?', 'audio': 'Jet', 'ans': 'Jet', 'opts': ['Jet', 'Jam', 'Jug', 'Jar']},
      {'prompt': 'Listen to the word family /ɛn/ "en": Which farm friend matches?', 'audio': 'Hen', 'ans': 'Hen', 'opts': ['Hen', 'Hat', 'Hut', 'Hop']},

      // Unit 4: Short i (-ib, -ip, -id)
      {'prompt': 'Listen to the crisp short i sound /ɪb/: Which word matches?', 'audio': 'Bib', 'ans': 'Bib', 'opts': ['Bib', 'Bob', 'Bat', 'Bed']},
      {'prompt': 'Listen to the word family /ɪp/ "ip": Which word has this sound?', 'audio': 'Zip', 'ans': 'Zip', 'opts': ['Zip', 'Zap', 'Zoo', 'Zebra']},
      {'prompt': 'Listen to the word family /ɪd/ "id": Which word matches?', 'audio': 'Kid', 'ans': 'Kid', 'opts': ['Kid', 'Kit', 'Key', 'King']},

      // Unit 5: Short i (-in, -ig, -ix, -it)
      {'prompt': 'Listen to the word family /ɪn/ "in": Which word has this sound?', 'audio': 'Pin', 'ans': 'Pin', 'opts': ['Pin', 'Pan', 'Pen', 'Pup']},
      {'prompt': 'Listen to the rhyming sound /ɪg/ "ig": Which sweet fruit matches?', 'audio': 'Fig', 'ans': 'Fig', 'opts': ['Fig', 'Fan', 'Fox', 'Fog']},
      {'prompt': 'Listen to the word family /ɪks/ "ix": Which number is this?', 'audio': 'Six', 'ans': 'Six', 'opts': ['Six', 'Sun', 'Sit', 'Sub']},

      // Unit 6: Short o (-ot, -op, -og)
      {'prompt': 'Listen to the open short o sound /ɒ/: Which sea friend is this?', 'audio': 'Octopus', 'ans': 'Octopus', 'opts': ['Octopus', 'Ostrich', 'Otter', 'Owl']},
      {'prompt': 'Listen to the word family /ɒt/ "ot": Which cooking helper is this?', 'audio': 'Pot', 'ans': 'Pot', 'opts': ['Pot', 'Pet', 'Pat', 'Pup']},
      {'prompt': 'Listen to the word family /ɒp/ "op": Which spinning toy matches?', 'audio': 'Top', 'ans': 'Top', 'opts': ['Top', 'Tub', 'Tap', 'Ten']},

      // Unit 7: Short u (-ug, -up, -ud)
      {'prompt': 'Listen to the relaxed short u sound /ʌg/: Which little crawler matches?', 'audio': 'Bug', 'ans': 'Bug', 'opts': ['Bug', 'Bag', 'Big', 'Bat']},
      {'prompt': 'Listen to the word family /ʌp/ "up": Which teacup friend matches?', 'audio': 'Cup', 'ans': 'Cup', 'opts': ['Cup', 'Cap', 'Cat', 'Cot']},
      {'prompt': 'Listen to the friendly pup sound /ʌp/: Which pet matches?', 'audio': 'Pup', 'ans': 'Pup', 'opts': ['Pup', 'Pig', 'Pot', 'Pan']},

      // Unit 8: Short u (-ut, -ub, -un)
      {'prompt': 'Listen to the word family /ʌt/ "ut": Which crunchy seed matches?', 'audio': 'Nut', 'ans': 'Nut', 'opts': ['Nut', 'Net', 'Not', 'Nib']},
      {'prompt': 'Listen to the word family /ʌb/ "ub": Which bath friend matches?', 'audio': 'Tub', 'ans': 'Tub', 'opts': ['Tub', 'Top', 'Tap', 'Tin']},
      {'prompt': 'Listen to the word family /ʌn/ "un": Which bakery treat matches?', 'audio': 'Bun', 'ans': 'Bun', 'opts': ['Bun', 'Bat', 'Bin', 'Bed']},
    ];

    for (int i = 0; i < lvl2Listening.length; i++) {
      final item = lvl2Listening[i];
      exercises.add(ExerciseModel(
        id: '${lvl2}_listening_${i + 1}',
        levelId: lvl2,
        skill: 'listening',
        type: 'audio_choice',
        promptText: item['prompt'] as String,
        audioText: item['audio'] as String,
        optionsJson: jsonEncode(item['opts']),
        correctAnswer: item['ans'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // 2. Level 2 Reading Exercises (Blend, Write & Match from Workbook Units 1–8)
    final lvl2Reading = [
      // Unit 1: Short a (-am, -an)
      {'prompt': 'Blend the sounds together:\nj + am = ___', 'audio': 'Jam', 'ans': 'jam', 'opts': ['jam', 'ram', 'fan', 'pan']},
      {'prompt': 'Blend the sounds together:\nf + an = ___', 'audio': 'Fan', 'ans': 'fan', 'opts': ['fan', 'can', 'pan', 'van']},
      {'prompt': 'Circle the matching word family:\nr___ (ram)', 'audio': 'Ram', 'ans': '-am', 'opts': ['-am', '-an', '-at']},

      // Unit 2: Short a (-ag, -ap, -at, -ad)
      {'prompt': 'Blend the sounds together:\nb + ag = ___', 'audio': 'Bag', 'ans': 'bag', 'opts': ['bag', 'rag', 'tag', 'wag']},
      {'prompt': 'Blend the sounds together:\nc + ap = ___', 'audio': 'Cap', 'ans': 'cap', 'opts': ['cap', 'map', 'nap', 'tap']},
      {'prompt': 'Circle the matching word family:\nh___ (hat)', 'audio': 'Hat', 'ans': '-at', 'opts': ['-at', '-ag', '-ap']},

      // Unit 3: Short e (-eb, -et, -en, -ed)
      {'prompt': 'Blend the sounds together:\nj + et = ___', 'audio': 'Jet', 'ans': 'jet', 'opts': ['jet', 'net', 'wet', 'pet']},
      {'prompt': 'Blend the sounds together:\nh + en = ___', 'audio': 'Hen', 'ans': 'hen', 'opts': ['hen', 'pen', 'ten', 'den']},
      {'prompt': 'Circle the matching word family:\nb___ (bed)', 'audio': 'Bed', 'ans': '-ed', 'opts': ['-ed', '-et', '-en']},

      // Unit 4: Short i (-ib, -ip, -id)
      {'prompt': 'Blend the sounds together:\nb + ib = ___', 'audio': 'Bib', 'ans': 'bib', 'opts': ['bib', 'rib', 'fib', 'nib']},
      {'prompt': 'Blend the sounds together:\nk + id = ___', 'audio': 'Kid', 'ans': 'kid', 'opts': ['kid', 'lid', 'hid', 'did']},
      {'prompt': 'Circle the matching word family:\nz___ (zip)', 'audio': 'Zip', 'ans': '-ip', 'opts': ['-ip', '-ib', '-id']},

      // Unit 5: Short i (-in, -ig, -ix, -it)
      {'prompt': 'Blend the sounds together:\np + in = ___', 'audio': 'Pin', 'ans': 'pin', 'opts': ['pin', 'fin', 'bin', 'win']},
      {'prompt': 'Blend the sounds together:\nw + ig = ___', 'audio': 'Wig', 'ans': 'wig', 'opts': ['wig', 'fig', 'pig', 'big']},
      {'prompt': 'Circle the matching word family:\ns___ (six)', 'audio': 'Six', 'ans': '-ix', 'opts': ['-ix', '-in', '-ig']},

      // Unit 6: Short o (-ot, -op, -og)
      {'prompt': 'Blend the sounds together:\np + ot = ___', 'audio': 'Pot', 'ans': 'pot', 'opts': ['pot', 'hot', 'dot', 'cot']},
      {'prompt': 'Blend the sounds together:\nh + op = ___', 'audio': 'Hop', 'ans': 'hop', 'opts': ['hop', 'top', 'mop', 'pop']},
      {'prompt': 'Circle the matching word family:\nm___ (mop)', 'audio': 'Mop', 'ans': '-op', 'opts': ['-op', '-ot', '-og']},

      // Unit 7: Short u (-ug, -up, -ud)
      {'prompt': 'Blend the sounds together:\nb + ug = ___', 'audio': 'Bug', 'ans': 'bug', 'opts': ['bug', 'rug', 'mug', 'jug']},
      {'prompt': 'Blend the sounds together:\nc + up = ___', 'audio': 'Cup', 'ans': 'cup', 'opts': ['cup', 'pup', 'sup', 'up']},
      {'prompt': 'Circle the matching word family:\nj___ (jug)', 'audio': 'Jug', 'ans': '-ug', 'opts': ['-ug', '-up', '-ud']},

      // Unit 8: Short u (-ut, -ub, -un)
      {'prompt': 'Blend the sounds together:\nn + ut = ___', 'audio': 'Nut', 'ans': 'nut', 'opts': ['nut', 'hut', 'cut', 'shut']},
      {'prompt': 'Blend the sounds together:\nc + ub = ___', 'audio': 'Cub', 'ans': 'cub', 'opts': ['cub', 'tub', 'sub', 'rub']},
      {'prompt': 'Circle the matching word family:\nb___ (bun)', 'audio': 'Bun', 'ans': '-un', 'opts': ['-un', '-ut', '-ub']},
    ];

    for (int i = 0; i < lvl2Reading.length; i++) {
      final item = lvl2Reading[i];
      exercises.add(ExerciseModel(
        id: '${lvl2}_reading_${i + 1}',
        levelId: lvl2,
        skill: 'reading',
        type: 'passage_quiz',
        promptText: item['prompt'] as String,
        audioText: item['audio'] as String,
        optionsJson: jsonEncode(item['opts']),
        correctAnswer: item['ans'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // 3. Level 2 Speaking Exercises (Phonics Sentences from PDF Units 1–8)
    final lvl2Speaking = [
      {'prompt': 'Read aloud clearly: "The woolly ram likes sweet red jam."', 'audio': 'Ram', 'ans': 'The woolly ram likes sweet red jam.'},
      {'prompt': 'Say the sentence: "A cool fan sits beside a pan and a can."', 'audio': 'Fan', 'ans': 'A cool fan sits beside a pan and a can.'},
      {'prompt': 'Pronounce clearly: "The orange cat ran past the blue can."', 'audio': 'Cat', 'ans': 'The orange cat ran past the blue can.'},
      {'prompt': 'Say aloud: "Dad packs a bright bag with a tag."', 'audio': 'Bag', 'ans': 'Dad packs a bright bag with a tag.'},
      {'prompt': 'Read aloud clearly: "Put on your blue cap and open the map."', 'audio': 'Cap', 'ans': 'Put on your blue cap and open the map.'},
      {'prompt': 'Say the sentence: "A gray rat wears a red hat near a bat."', 'audio': 'Rat', 'ans': 'A gray rat wears a red hat near a bat.'},
      {'prompt': 'Pronounce clearly: "A silver web shines above a speckled egg."', 'audio': 'Web', 'ans': 'A silver web shines above a speckled egg.'},
      {'prompt': 'Say aloud: "A red jet zooms past the green net."', 'audio': 'Jet', 'ans': 'A red jet zooms past the green net.'},
      {'prompt': 'Read aloud clearly: "The brown hen rests on a cozy bed."', 'audio': 'Hen', 'ans': 'The brown hen rests on a cozy bed.'},
      {'prompt': 'Say the sentence: "The baby has a star bib and a shiny pen nib."', 'audio': 'Bib', 'ans': 'The baby has a star bib and a shiny pen nib.'},
      {'prompt': 'Pronounce clearly: "The happy kid lifts a lid and sees a pink pig."', 'audio': 'Kid', 'ans': 'The happy kid lifts a lid and sees a pink pig.'},
      {'prompt': 'Say aloud: "See the dolphin fin and drop paper in the green bin."', 'audio': 'Fin', 'ans': 'See the dolphin fin and drop paper in the green bin.'},
      {'prompt': 'Read aloud clearly: "Eat a sweet purple fig while wearing a rainbow wig."', 'audio': 'Fig', 'ans': 'Eat a sweet purple fig while wearing a rainbow wig.'},
      {'prompt': 'Say the sentence: "The purple octopus watches a hot red pot."', 'audio': 'Octopus', 'ans': 'The purple octopus watches a hot red pot.'},
      {'prompt': 'Pronounce clearly: "A red bug sits on a rug near a yellow mug."', 'audio': 'Bug', 'ans': 'A red bug sits on a rug near a yellow mug.'},
      {'prompt': 'Say aloud: "Eat a warm bun and run in the bright sun!"', 'audio': 'Bun', 'ans': 'Eat a warm bun and run in the bright sun!'},
    ];

    for (int i = 0; i < lvl2Speaking.length; i++) {
      final item = lvl2Speaking[i];
      exercises.add(ExerciseModel(
        id: '${lvl2}_speaking_${i + 1}',
        levelId: lvl2,
        skill: 'speaking',
        type: 'speech_match',
        promptText: item['prompt'] as String,
        audioText: item['audio'] as String,
        optionsJson: jsonEncode([item['ans']]),
        correctAnswer: item['ans'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // 4. Level 2 Writing Exercises (CVC Word Builder)
    final lvl2Writing = [
      {'word': 'RAM', 'hint': 'Spell the word: RAM'},
      {'word': 'JAM', 'hint': 'Spell the word: JAM'},
      {'word': 'FAN', 'hint': 'Spell the word: FAN'},
      {'word': 'BAG', 'hint': 'Spell the word: BAG'},
      {'word': 'CAP', 'hint': 'Spell the word: CAP'},
      {'word': 'BAT', 'hint': 'Spell the word: BAT'},
      {'word': 'JET', 'hint': 'Spell the word: JET'},
      {'word': 'HEN', 'hint': 'Spell the word: HEN'},
      {'word': 'BED', 'hint': 'Spell the word: BED'},
      {'word': 'PIG', 'hint': 'Spell the word: PIG'},
      {'word': 'POT', 'hint': 'Spell the word: POT'},
      {'word': 'BUG', 'hint': 'Spell the word: BUG'},
    ];

    for (int i = 0; i < lvl2Writing.length; i++) {
      final item = lvl2Writing[i];
      exercises.add(ExerciseModel(
        id: '${lvl2}_writing_${i + 1}',
        levelId: lvl2,
        skill: 'writing',
        type: 'word_arrange',
        promptText: item['hint'] as String,
        audioText: item['word'] as String,
        optionsJson: jsonEncode([]),
        correctAnswer: item['word'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // =========================================================================
    // KIDS TRACK: LEVEL 3 — LONG VOWELS ADVENTURE (Magic e & Vowel Teams)
    // Pedagogy: Magic e Rules (a_e, i_e, o_e, u_e) -> Vowel Teams (ai, ee, oa) ->
    // Real illustrations from PDF -> Word Tracing & Spelling -> Fluency
    // =========================================================================
    const lvl3 = 'kids_lvl_3';

    // 1. Level 3 Listening Exercises (Magic e & Vowel Teams across 8 Units)
    final lvl3Listening = [
      // Unit 1: Long a (a_e Magic e)
      {'prompt': 'Listen to the Long a sound /eɪ/: Which sweet treat is this?', 'audio': 'Cake', 'ans': 'Cake', 'opts': ['Cake', 'Cat', 'Cap', 'Can']},
      {'prompt': 'Listen to the Magic e sound: Which word says its own name /eɪ/?', 'audio': 'Lake', 'ans': 'Lake', 'opts': ['Lake', 'Lock', 'Lip', 'Log']},
      {'prompt': 'Listen to the Magic e word /eɪm/: Which word matches?', 'audio': 'Game', 'ans': 'Game', 'opts': ['Game', 'Gum', 'Got', 'Gem']},

      // Unit 2: Long i (i_e Magic e)
      {'prompt': 'Listen to the Long i sound /aɪ/: Which riding friend is this?', 'audio': 'Bike', 'ans': 'Bike', 'opts': ['Bike', 'Back', 'Box', 'Bug']},
      {'prompt': 'Listen to the Magic e sound /aɪt/: Which flying friend matches?', 'audio': 'Kite', 'ans': 'Kite', 'opts': ['Kite', 'Kit', 'Kid', 'Key']},
      {'prompt': 'Listen to the Long i number sound /aɪv/: Which number matches?', 'audio': 'Five', 'ans': 'Five', 'opts': ['Five', 'Fox', 'Fan', 'Fin']},

      // Unit 3: Long o & u (o_e, u_e Magic e)
      {'prompt': 'Listen to the Long o Magic e sound /oʊn/: Which word matches?', 'audio': 'Bone', 'ans': 'Bone', 'opts': ['Bone', 'Bun', 'Bin', 'Bat']},
      {'prompt': 'Listen to the Long o flower sound /oʊz/: Which flower matches?', 'audio': 'Rose', 'ans': 'Rose', 'opts': ['Rose', 'Rat', 'Red', 'Rug']},
      {'prompt': 'Listen to the Long u Magic e sound /juːb/: Which 3D shape matches?', 'audio': 'Cube', 'ans': 'Cube', 'opts': ['Cube', 'Cub', 'Cup', 'Cap']},

      // Unit 4: Long a (ai, ay Vowel Teams)
      {'prompt': 'Listen to the Vowel Team ai sound /eɪn/: Which weather matches?', 'audio': 'Rain', 'ans': 'Rain', 'opts': ['Rain', 'Ran', 'Rug', 'Rat']},
      {'prompt': 'Listen to the Vowel Team ai sound /eɪl/: Which slow friend matches?', 'audio': 'Snail', 'ans': 'Snail', 'opts': ['Snail', 'Snake', 'Sun', 'Six']},
      {'prompt': 'Listen to the Vowel Team ay sound /eɪ/: Which serving dish matches?', 'audio': 'Tray', 'ans': 'Tray', 'opts': ['Tray', 'Tub', 'Top', 'Tin']},

      // Unit 5: Long e (ee, ea, ey, y Vowel Teams)
      {'prompt': 'Listen to the Long e sound /iː/: Which buzzing friend matches?', 'audio': 'Bee', 'ans': 'Bee', 'opts': ['Bee', 'Bat', 'Bed', 'Bug']},
      {'prompt': 'Listen to the Vowel Team ea sound /iːf/: Which plant part matches?', 'audio': 'Leaf', 'ans': 'Leaf', 'opts': ['Leaf', 'Log', 'Lip', 'Lid']},
      {'prompt': 'Listen to the Vowel Team ey sound /iː/: Which helper unlocks doors?', 'audio': 'Key', 'ans': 'Key', 'opts': ['Key', 'Kid', 'Kit', 'Kite']},

      // Unit 6: Long i (igh, ie, y Special Spellings)
      {'prompt': 'Listen to the Special Spelling igh /aɪt/: Which bright word matches?', 'audio': 'Light', 'ans': 'Light', 'opts': ['Light', 'Lip', 'Lid', 'Lake']},
      {'prompt': 'Listen to the Long i sound /aɪ/: Which sweet pie matches?', 'audio': 'Pie', 'ans': 'Pie', 'opts': ['Pie', 'Pan', 'Pig', 'Pot']},
      {'prompt': 'Listen to the -y Long i sound /aɪ/: Which sky flyer matches?', 'audio': 'Fly', 'ans': 'Fly', 'opts': ['Fly', 'Fan', 'Fin', 'Fig']},

      // Unit 7: Long o (oa, ow Vowel Teams)
      {'prompt': 'Listen to the Vowel Team oa sound /oʊt/: Which boat matches?', 'audio': 'Boat', 'ans': 'Boat', 'opts': ['Boat', 'Bat', 'Bed', 'Bun']},
      {'prompt': 'Listen to the Vowel Team oa sound /oʊt/: Which friendly animal matches?', 'audio': 'Goat', 'ans': 'Goat', 'opts': ['Goat', 'Gift', 'Gum', 'Get']},
      {'prompt': 'Listen to the Vowel Team ow sound /oʊ/: Which winter weather matches?', 'audio': 'Snow', 'ans': 'Snow', 'opts': ['Snow', 'Sun', 'Six', 'Sub']},

      // Unit 8: Long u (ue, ui, oo Fluency)
      {'prompt': 'Listen to the Long u color sound /uː/: Which color matches?', 'audio': 'Blue', 'ans': 'Blue', 'opts': ['Blue', 'Bat', 'Bag', 'Bed']},
      {'prompt': 'Listen to the Vowel Team ui sound /uːs/: Which fresh drink matches?', 'audio': 'Juice', 'ans': 'Juice', 'opts': ['Juice', 'Jam', 'Jet', 'Jug']},
      {'prompt': 'Listen to the Vowel Team oo sound /uːn/: Which glowing night friend matches?', 'audio': 'Moon', 'ans': 'Moon', 'opts': ['Moon', 'Mop', 'Mug', 'Map']},
    ];

    for (int i = 0; i < lvl3Listening.length; i++) {
      final item = lvl3Listening[i];
      exercises.add(ExerciseModel(
        id: '${lvl3}_listening_${i + 1}',
        levelId: lvl3,
        skill: 'listening',
        type: 'audio_choice',
        promptText: item['prompt'] as String,
        audioText: item['audio'] as String,
        optionsJson: jsonEncode(item['opts']),
        correctAnswer: item['ans'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // 2. Level 3 Reading Exercises (Magic e, Vowel Teams & Endings from Workbook Units 1–8)
    final lvl3Reading = [
      // Unit 1: Long a (a_e Magic e)
      {'prompt': 'Add Magic e to make a Long a word:\ntap → tap + e = ___', 'audio': 'Tape', 'ans': 'tape', 'opts': ['tape', 'take', 'tame', 'tap']},
      {'prompt': 'Add Magic e to make a Long a word:\ncap → cap + e = ___', 'audio': 'Cape', 'ans': 'cape', 'opts': ['cape', 'cake', 'cane', 'cap']},
      {'prompt': 'Circle the matching Long a ending:\nc___ (cake)', 'audio': 'Cake', 'ans': '-ake', 'opts': ['-ake', '-ame', '-ave']},

      // Unit 2: Long i (i_e Magic e)
      {'prompt': 'Add Magic e to make a Long i word:\nkit → kit + e = ___', 'audio': 'Kite', 'ans': 'kite', 'opts': ['kite', 'bite', 'hike', 'kit']},
      {'prompt': 'Add Magic e to make a Long i word:\npin → pin + e = ___', 'audio': 'Pine', 'ans': 'pine', 'opts': ['pine', 'fine', 'line', 'pin']},
      {'prompt': 'Circle the matching Long i ending:\nb___ (bike)', 'audio': 'Bike', 'ans': '-ike', 'opts': ['-ike', '-ine', '-ive']},

      // Unit 3: Long o & u (o_e, u_e Magic e)
      {'prompt': 'Add Magic e to make a Long o word:\nhop → hop + e = ___', 'audio': 'Hope', 'ans': 'hope', 'opts': ['hope', 'home', 'hole', 'hop']},
      {'prompt': 'Add Magic e to make a Long u word:\ncub → cub + e = ___', 'audio': 'Cube', 'ans': 'cube', 'opts': ['cube', 'tube', 'cute', 'cub']},
      {'prompt': 'Circle the matching Magic e pattern:\nb___n___ (bone)', 'audio': 'Bone', 'ans': 'o_e', 'opts': ['o_e', 'u_e', 'a_e']},

      // Unit 4: Long a (ai, ay Vowel Teams)
      {'prompt': 'Blend the Vowel Team:\nr + ain = ___', 'audio': 'Rain', 'ans': 'rain', 'opts': ['rain', 'train', 'pain', 'gain']},
      {'prompt': 'Blend the Vowel Team:\nsn + ail = ___', 'audio': 'Snail', 'ans': 'snail', 'opts': ['snail', 'sail', 'tail', 'nail']},
      {'prompt': 'Circle the matching Vowel Team:\ntr___n (train)', 'audio': 'Train', 'ans': 'ai', 'opts': ['ai', 'ay', 'ee']},

      // Unit 5: Long e (ee, ea, ey, y Vowel Teams)
      {'prompt': 'Blend the Vowel Team:\ntr + ee = ___', 'audio': 'Tree', 'ans': 'tree', 'opts': ['tree', 'bee', 'free', 'see']},
      {'prompt': 'Blend the Vowel Team:\np + each = ___', 'audio': 'Peach', 'ans': 'peach', 'opts': ['peach', 'beach', 'reach', 'teach']},
      {'prompt': 'Circle the matching Long e spelling:\nl___f (leaf)', 'audio': 'Leaf', 'ans': 'ea', 'opts': ['ea', 'ee', 'ey']},

      // Unit 6: Long i (igh, ie, y Special Spellings)
      {'prompt': 'Blend the Special Spelling:\nl + ight = ___', 'audio': 'Light', 'ans': 'light', 'opts': ['light', 'night', 'right', 'sight']},
      {'prompt': 'Blend the Special Spelling:\np + ie = ___', 'audio': 'Pie', 'ans': 'pie', 'opts': ['pie', 'tie', 'die', 'lie']},
      {'prompt': 'Circle the matching Long i spelling:\nn___t (night)', 'audio': 'Night', 'ans': 'igh', 'opts': ['igh', 'ie', 'y']},

      // Unit 7: Long o (oa, ow Vowel Teams)
      {'prompt': 'Blend the Vowel Team:\nb + oat = ___', 'audio': 'Boat', 'ans': 'boat', 'opts': ['boat', 'coat', 'goat', 'float']},
      {'prompt': 'Blend the Vowel Team:\nsn + ow = ___', 'audio': 'Snow', 'ans': 'snow', 'opts': ['snow', 'slow', 'blow', 'glow']},
      {'prompt': 'Circle the matching Vowel Team:\nc___t (coat)', 'audio': 'Coat', 'ans': 'oa', 'opts': ['oa', 'ow', 'oo']},

      // Unit 8: Long u (ue, ui, oo Fluency)
      {'prompt': 'Blend the Vowel Team:\nbl + ue = ___', 'audio': 'Blue', 'ans': 'blue', 'opts': ['blue', 'glue', 'true', 'clue']},
      {'prompt': 'Blend the Vowel Team:\nfr + uit = ___', 'audio': 'Fruit', 'ans': 'fruit', 'opts': ['fruit', 'suit', 'juice', 'flute']},
      {'prompt': 'Circle the matching Long u team:\ngl___ (glue)', 'audio': 'Glue', 'ans': 'ue', 'opts': ['ue', 'ui', 'oo']},
    ];

    for (int i = 0; i < lvl3Reading.length; i++) {
      final item = lvl3Reading[i];
      exercises.add(ExerciseModel(
        id: '${lvl3}_reading_${i + 1}',
        levelId: lvl3,
        skill: 'reading',
        type: 'passage_quiz',
        promptText: item['prompt'] as String,
        audioText: item['audio'] as String,
        optionsJson: jsonEncode(item['opts']),
        correctAnswer: item['ans'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // 3. Level 3 Speaking Exercises (Phonics Sentences from PDF Units 1–8)
    final lvl3Speaking = [
      {'prompt': 'Read aloud clearly: "Let us bake a sweet cake beside the blue lake."', 'audio': 'Cake', 'ans': 'Let us bake a sweet cake beside the blue lake.'},
      {'prompt': 'Say the sentence: "Play a fun game near the wooden garden gate."', 'audio': 'Game', 'ans': 'Play a fun game near the wooden garden gate.'},
      {'prompt': 'Pronounce clearly: "Watch the sparkling wave and pass the yellow tape."', 'audio': 'Wave', 'ans': 'Watch the sparkling wave and pass the yellow tape.'},
      {'prompt': 'Say aloud: "Ride your red bike and fly a bright kite!"', 'audio': 'Bike', 'ans': 'Ride your red bike and fly a bright kite!'},
      {'prompt': 'Read aloud clearly: "Pick a green lime under the tall snowy pine."', 'audio': 'Pine', 'ans': 'Pick a green lime under the tall snowy pine.'},
      {'prompt': 'Say the sentence: "Count five busy bees flying around the golden hive."', 'audio': 'Five', 'ans': 'Count five busy bees flying around the golden hive.'},
      {'prompt': 'Pronounce clearly: "The puppy hides a white bone beside a red rose."', 'audio': 'Bone', 'ans': 'The puppy hides a white bone beside a red rose.'},
      {'prompt': 'Say aloud: "A cute mule looks at a colorful cube and a paint tube."', 'audio': 'Mule', 'ans': 'A cute mule looks at a colorful cube and a paint tube.'},
      {'prompt': 'Read aloud clearly: "The bright train speeds gently through the soft rain."', 'audio': 'Train', 'ans': 'The bright train speeds gently through the soft rain.'},
      {'prompt': 'Say the sentence: "A little snail carries a heart-sealed letter in the mail."', 'audio': 'Snail', 'ans': 'A little snail carries a heart-sealed letter in the mail.'},
      {'prompt': 'Pronounce clearly: "A happy yellow bee buzzes around the big green tree."', 'audio': 'Bee', 'ans': 'A happy yellow bee buzzes around the big green tree.'},
      {'prompt': 'Say aloud: "The smiling monkey found a shiny golden key!"', 'audio': 'Monkey', 'ans': 'The smiling monkey found a shiny golden key!'},
      {'prompt': 'Read aloud clearly: "Turn on the warm light during the starry night."', 'audio': 'Light', 'ans': 'Turn on the warm light during the starry night.'},
      {'prompt': 'Say the sentence: "Watch the little bug fly high across the rainbow sky."', 'audio': 'Sky', 'ans': 'Watch the little bug fly high across the rainbow sky.'},
      {'prompt': 'Pronounce clearly: "The white goat wears a warm coat on a wooden boat."', 'audio': 'Goat', 'ans': 'The white goat wears a warm coat on a wooden boat.'},
      {'prompt': 'Say aloud: "Color the sky blue and stick the stars with white glue."', 'audio': 'Blue', 'ans': 'Color the sky blue and stick the stars with white glue.'},
    ];

    for (int i = 0; i < lvl3Speaking.length; i++) {
      final item = lvl3Speaking[i];
      exercises.add(ExerciseModel(
        id: '${lvl3}_speaking_${i + 1}',
        levelId: lvl3,
        skill: 'speaking',
        type: 'speech_match',
        promptText: item['prompt'] as String,
        audioText: item['audio'] as String,
        optionsJson: jsonEncode([item['ans']]),
        correctAnswer: item['ans'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // 4. Level 3 Writing Exercises (Magic e & Vowel Teams Word Builder)
    final lvl3Writing = [
      {'word': 'CAKE', 'hint': 'Spell the word: CAKE'},
      {'word': 'LAKE', 'hint': 'Spell the word: LAKE'},
      {'word': 'BIKE', 'hint': 'Spell the word: BIKE'},
      {'word': 'KITE', 'hint': 'Spell the word: KITE'},
      {'word': 'BONE', 'hint': 'Spell the word: BONE'},
      {'word': 'ROSE', 'hint': 'Spell the word: ROSE'},
      {'word': 'RAIN', 'hint': 'Spell the word: RAIN'},
      {'word': 'TRAIN', 'hint': 'Spell the word: TRAIN'},
      {'word': 'BEE', 'hint': 'Spell the word: BEE'},
      {'word': 'TREE', 'hint': 'Spell the word: TREE'},
      {'word': 'BOAT', 'hint': 'Spell the word: BOAT'},
      {'word': 'MOON', 'hint': 'Spell the word: MOON'},
    ];

    for (int i = 0; i < lvl3Writing.length; i++) {
      final item = lvl3Writing[i];
      exercises.add(ExerciseModel(
        id: '${lvl3}_writing_${i + 1}',
        levelId: lvl3,
        skill: 'writing',
        type: 'word_arrange',
        promptText: item['hint'] as String,
        audioText: item['word'] as String,
        optionsJson: jsonEncode([]),
        correctAnswer: item['word'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }


    // =========================================================================
    // KIDS TRACK: LEVEL 4 — CONSONANT BLENDS & DIGRAPHS ADVENTURE [UNITS 1–8]
    // =========================================================================
    const lvl4 = 'kids_lvl_4';

    // 1. Level 4 Listening Exercises (Blends & Digraphs Units 1–8)
    final lvl4Listening = [
      // Unit 1: L-Blends (bl, cl, fl, gl, pl, sl)
      {'prompt': 'Listen to the L-blend sound /bl/: Which cozy item matches?', 'audio': 'Blanket', 'ans': 'Blanket', 'opts': ['Blanket', 'Clock', 'Flag', 'Slide']},
      {'prompt': 'Listen to the L-blend sound /kl/: Which ticking friend matches?', 'audio': 'Clock', 'ans': 'Clock', 'opts': ['Clock', 'Glass', 'Plane', 'Blanket']},
      {'prompt': 'Listen to the L-blend sound /fl/: Which waving item matches?', 'audio': 'Flag', 'ans': 'Flag', 'opts': ['Flag', 'Slide', 'Plane', 'Clock']},

      // Unit 2: R-Blends (br, cr, dr, fr, gr, tr)
      {'prompt': 'Listen to the R-blend sound /br/: Which breakfast food matches?', 'audio': 'Bread', 'ans': 'Bread', 'opts': ['Bread', 'Crab', 'Drum', 'Frog']},
      {'prompt': 'Listen to the R-blend sound /kr/: Which beach friend matches?', 'audio': 'Crab', 'ans': 'Crab', 'opts': ['Crab', 'Grapes', 'Truck', 'Drum']},
      {'prompt': 'Listen to the R-blend sound /dr/: Which musical instrument matches?', 'audio': 'Drum', 'ans': 'Drum', 'opts': ['Drum', 'Frog', 'Bread', 'Truck']},

      // Unit 3: S-Blends (sn, sp, st, sw, sm, sk)
      {'prompt': 'Listen to the S-blend sound /sn/: Which garden friend matches?', 'audio': 'Snail', 'ans': 'Snail', 'opts': ['Snail', 'Spoon', 'Star', 'Swan']},
      {'prompt': 'Listen to the S-blend sound /sp/: Which kitchen helper matches?', 'audio': 'Spoon', 'ans': 'Spoon', 'opts': ['Spoon', 'Star', 'Sweater', 'Spider']},
      {'prompt': 'Listen to the S-blend sound /st/: Which night sky friend matches?', 'audio': 'Star', 'ans': 'Star', 'opts': ['Star', 'Snail', 'Swan', 'Spider']},

      // Unit 4: Digraphs (ch, tch, sh)
      {'prompt': 'Listen to the Digraph /tʃ/ "ch": Which furniture matches?', 'audio': 'Chair', 'ans': 'Chair', 'opts': ['Chair', 'Chick', 'Sheep', 'Ship']},
      {'prompt': 'Listen to the Digraph /tʃ/ "tch": Which time helper matches?', 'audio': 'Watch', 'ans': 'Watch', 'opts': ['Watch', 'Shell', 'Ship', 'Chick']},
      {'prompt': 'Listen to the Digraph /ʃ/ "sh": Which woolly friend matches?', 'audio': 'Sheep', 'ans': 'Sheep', 'opts': ['Sheep', 'Ship', 'Shell', 'Chair']},

      // Unit 5: Digraphs (th, wh, ph)
      {'prompt': 'Listen to the Digraph /θ/ "th": Which lucky number matches?', 'audio': 'Three', 'ans': 'Three', 'opts': ['Three', 'Whale', 'Wheel', 'Phone']},
      {'prompt': 'Listen to the Digraph /w/ "wh": Which ocean giant matches?', 'audio': 'Whale', 'ans': 'Whale', 'opts': ['Whale', 'Wheel', 'Whistle', 'Dolphin']},
      {'prompt': 'Listen to the Digraph /f/ "ph": Which communication tool matches?', 'audio': 'Phone', 'ans': 'Phone', 'opts': ['Phone', 'Dolphin', 'Whale', 'Three']},

      // Unit 6: Silent & Special Pairs (kn, wr, mb, ck, qu)
      {'prompt': 'Listen to the Silent k /n/ sound: Which castle warrior matches?', 'audio': 'Knight', 'ans': 'Knight', 'opts': ['Knight', 'Wreath', 'Lamb', 'Duck']},
      {'prompt': 'Listen to the Silent w /r/ sound: Which festive ring matches?', 'audio': 'Wreath', 'ans': 'Wreath', 'opts': ['Wreath', 'Knight', 'Lamb', 'Queen']},
      {'prompt': 'Listen to the Silent b /m/ sound: Which gentle friend matches?', 'audio': 'Lamb', 'ans': 'Lamb', 'opts': ['Lamb', 'Duck', 'Quilt', 'Queen']},

      // Unit 7: Ending Teams (nt, nk, ng, nd, ll)
      {'prompt': 'Listen to the Ending blend /nt/: Which camping home matches?', 'audio': 'Tent', 'ans': 'Tent', 'opts': ['Tent', 'Bank', 'Ring', 'Bell']},
      {'prompt': 'Listen to the Ending sound /ŋk/: Where do we save coins?', 'audio': 'Bank', 'ans': 'Bank', 'opts': ['Bank', 'Ring', 'Swing', 'Pond']},
      {'prompt': 'Listen to the Ending sound /ŋ/ "ng": Which sparkly jewelry matches?', 'audio': 'Ring', 'ans': 'Ring', 'opts': ['Ring', 'Swing', 'Pond', 'Bell']},

      // Unit 8: Final Blends & Soft c/g (lt, mp, sk, st, c, g)
      {'prompt': 'Listen to the Final blend /lt/: Which waist accessory matches?', 'audio': 'Belt', 'ans': 'Belt', 'opts': ['Belt', 'Lamp', 'Desk', 'Nest']},
      {'prompt': 'Listen to the Final blend /mp/: Which glowing light matches?', 'audio': 'Lamp', 'ans': 'Lamp', 'opts': ['Lamp', 'Belt', 'Desk', 'Circus']},
      {'prompt': 'Listen to the Soft c sound /s/: Which fun show matches?', 'audio': 'Circus', 'ans': 'Circus', 'opts': ['Circus', 'Giraffe', 'Desk', 'Nest']},
    ];

    for (int i = 0; i < lvl4Listening.length; i++) {
      final item = lvl4Listening[i];
      exercises.add(ExerciseModel(
        id: '${lvl4}_listening_${i + 1}',
        levelId: lvl4,
        skill: 'listening',
        type: 'audio_choice',
        promptText: item['prompt'] as String,
        audioText: item['audio'] as String,
        optionsJson: jsonEncode(item['opts']),
        correctAnswer: item['ans'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // 2. Level 4 Reading Exercises (Blends & Digraphs Units 1–8)
    final lvl4Reading = [
      // Unit 1: L-Blends
      {'prompt': 'Blend the L-blend word:\nbl + anket = ___', 'audio': 'Blanket', 'ans': 'blanket', 'opts': ['blanket', 'clock', 'flag', 'glass']},
      {'prompt': 'Blend the L-blend word:\ncl + ock = ___', 'audio': 'Clock', 'ans': 'clock', 'opts': ['clock', 'plane', 'slide', 'glass']},
      {'prompt': 'Circle the matching L-blend:\n___ag (flag)', 'audio': 'Flag', 'ans': 'fl', 'opts': ['fl', 'bl', 'cl']},

      // Unit 2: R-Blends
      {'prompt': 'Blend the R-blend word:\nbr + ead = ___', 'audio': 'Bread', 'ans': 'bread', 'opts': ['bread', 'crab', 'drum', 'frog']},
      {'prompt': 'Blend the R-blend word:\ncr + ab = ___', 'audio': 'Crab', 'ans': 'crab', 'opts': ['crab', 'truck', 'grapes', 'drum']},
      {'prompt': 'Circle the matching R-blend:\n___um (drum)', 'audio': 'Drum', 'ans': 'dr', 'opts': ['dr', 'br', 'fr']},

      // Unit 3: S-Blends
      {'prompt': 'Blend the S-blend word:\nsp + oon = ___', 'audio': 'Spoon', 'ans': 'spoon', 'opts': ['spoon', 'star', 'swan', 'snail']},
      {'prompt': 'Blend the S-blend word:\nst + ar = ___', 'audio': 'Star', 'ans': 'star', 'opts': ['star', 'spoon', 'swan', 'spider']},
      {'prompt': 'Circle the matching S-blend:\n___ider (spider)', 'audio': 'Spider', 'ans': 'sp', 'opts': ['sp', 'st', 'sn']},

      // Unit 4: Digraphs
      {'prompt': 'Blend the Digraph word:\nch + air = ___', 'audio': 'Chair', 'ans': 'chair', 'opts': ['chair', 'chick', 'watch', 'sheep']},
      {'prompt': 'Blend the Digraph word:\nsh + eep = ___', 'audio': 'Sheep', 'ans': 'sheep', 'opts': ['sheep', 'ship', 'shell', 'chair']},
      {'prompt': 'Circle the matching Digraph:\nwa___ (watch)', 'audio': 'Watch', 'ans': 'tch', 'opts': ['tch', 'ch', 'sh']},

      // Unit 5: Digraphs
      {'prompt': 'Blend the Digraph word:\nth + ree = ___', 'audio': 'Three', 'ans': 'three', 'opts': ['three', 'whale', 'wheel', 'phone']},
      {'prompt': 'Blend the Digraph word:\nwh + ale = ___', 'audio': 'Whale', 'ans': 'whale', 'opts': ['whale', 'wheel', 'whistle', 'phone']},
      {'prompt': 'Circle the matching Digraph:\ndol___in (dolphin)', 'audio': 'Dolphin', 'ans': 'ph', 'opts': ['ph', 'th', 'wh']},

      // Unit 6: Silent & Special Pairs
      {'prompt': 'Blend the Silent Pair word:\nkn + ight = ___', 'audio': 'Knight', 'ans': 'knight', 'opts': ['knight', 'wreath', 'lamb', 'duck']},
      {'prompt': 'Blend the Silent Pair word:\nwr + eath = ___', 'audio': 'Wreath', 'ans': 'wreath', 'opts': ['wreath', 'knight', 'lamb', 'quilt']},
      {'prompt': 'Circle the silent letter pair:\nl___ (lamb)', 'audio': 'Lamb', 'ans': 'mb', 'opts': ['mb', 'kn', 'wr']},

      // Unit 7: Ending Teams
      {'prompt': 'Blend the ending team:\nt + ent = ___', 'audio': 'Tent', 'ans': 'tent', 'opts': ['tent', 'bank', 'ring', 'pond']},
      {'prompt': 'Blend the ending team:\nr + ing = ___', 'audio': 'Ring', 'ans': 'ring', 'opts': ['ring', 'swing', 'bank', 'bell']},
      {'prompt': 'Circle the ending blend:\nb___ (bell)', 'audio': 'Bell', 'ans': 'll', 'opts': ['ll', 'nt', 'nd']},

      // Unit 8: Final Blends & Soft c/g
      {'prompt': 'Blend the final blend word:\nb + elt = ___', 'audio': 'Belt', 'ans': 'belt', 'opts': ['belt', 'lamp', 'desk', 'nest']},
      {'prompt': 'Blend the final blend word:\nl + amp = ___', 'audio': 'Lamp', 'ans': 'lamp', 'opts': ['lamp', 'desk', 'nest', 'belt']},
      {'prompt': 'Circle the soft g sound:\n___iraffe (giraffe)', 'audio': 'Giraffe', 'ans': 'g', 'opts': ['g', 'c', 'j']},
    ];

    for (int i = 0; i < lvl4Reading.length; i++) {
      final item = lvl4Reading[i];
      exercises.add(ExerciseModel(
        id: '${lvl4}_reading_${i + 1}',
        levelId: lvl4,
        skill: 'reading',
        type: 'passage_quiz',
        promptText: item['prompt'] as String,
        audioText: item['audio'] as String,
        optionsJson: jsonEncode(item['opts']),
        correctAnswer: item['ans'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // 3. Level 4 Speaking Exercises (Phonics Sentences Units 1–8)
    final lvl4Speaking = [
      {'prompt': 'Read aloud clearly: "A blue blanket and a red clock sit beside the plane."', 'audio': 'Blanket', 'ans': 'A blue blanket and a red clock sit beside the plane.'},
      {'prompt': 'Say the sentence: "The little frog jumps on the drum near the truck."', 'audio': 'Frog', 'ans': 'The little frog jumps on the drum near the truck.'},
      {'prompt': 'Pronounce clearly: "A smiling snail looks at a bright shining star."', 'audio': 'Star', 'ans': 'A smiling snail looks at a bright shining star.'},
      {'prompt': 'Say aloud: "Look at the cute chick sitting on the brown chair."', 'audio': 'Chair', 'ans': 'Look at the cute chick sitting on the brown chair.'},
      {'prompt': 'Read aloud clearly: "The big ship sails on water to find a shiny shell."', 'audio': 'Ship', 'ans': 'The big ship sails on water to find a shiny shell.'},
      {'prompt': 'Say the sentence: "Three playful dolphins swim beside the giant blue whale."', 'audio': 'Whale', 'ans': 'Three playful dolphins swim beside the giant blue whale.'},
      {'prompt': 'Pronounce clearly: "The brave knight holds a golden key near the green wreath."', 'audio': 'Knight', 'ans': 'The brave knight holds a golden key near the green wreath.'},
      {'prompt': 'Say aloud: "A gentle little lamb sleeps warmly under the quilt."', 'audio': 'Lamb', 'ans': 'A gentle little lamb sleeps warmly under the quilt.'},
      {'prompt': 'Read aloud clearly: "Pitch a cozy tent beside the calm green pond."', 'audio': 'Tent', 'ans': 'Pitch a cozy tent beside the calm green pond.'},
      {'prompt': 'Say the sentence: "The silver bell rings while children play on the swing."', 'audio': 'Bell', 'ans': 'The silver bell rings while children play on the swing.'},
      {'prompt': 'Pronounce clearly: "Fasten your belt and turn on the desk lamp."', 'audio': 'Lamp', 'ans': 'Fasten your belt and turn on the desk lamp.'},
      {'prompt': 'Say aloud: "A cheerful giraffe welcomes friends at the colorful circus."', 'audio': 'Giraffe', 'ans': 'A cheerful giraffe welcomes friends at the colorful circus.'},
      {'prompt': 'Read aloud clearly: "Watch the clock tick and slide down the tall playground slide."', 'audio': 'Slide', 'ans': 'Watch the clock tick and slide down the tall playground slide.'},
      {'prompt': 'Say the sentence: "The red crab snacks on juicy purple grapes."', 'audio': 'Crab', 'ans': 'The red crab snacks on juicy purple grapes.'},
      {'prompt': 'Pronounce clearly: "Blow a silver whistle and talk on the mobile phone."', 'audio': 'Whistle', 'ans': 'Blow a silver whistle and talk on the mobile phone.'},
      {'prompt': 'Say aloud: "A tiny bird rests inside its nest on the wooden desk."', 'audio': 'Nest', 'ans': 'A tiny bird rests inside its nest on the wooden desk.'},
    ];

    for (int i = 0; i < lvl4Speaking.length; i++) {
      final item = lvl4Speaking[i];
      exercises.add(ExerciseModel(
        id: '${lvl4}_speaking_${i + 1}',
        levelId: lvl4,
        skill: 'speaking',
        type: 'speech_match',
        promptText: item['prompt'] as String,
        audioText: item['audio'] as String,
        optionsJson: jsonEncode([item['ans']]),
        correctAnswer: item['ans'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // 4. Level 4 Writing Exercises (Word Builder Units 1–8)
    final lvl4Writing = [
      {'word': 'CLOCK', 'hint': 'Spell the word: CLOCK'},
      {'word': 'FLAG', 'hint': 'Spell the word: FLAG'},
      {'word': 'DRUM', 'hint': 'Spell the word: DRUM'},
      {'word': 'FROG', 'hint': 'Spell the word: FROG'},
      {'word': 'STAR', 'hint': 'Spell the word: STAR'},
      {'word': 'CHAIR', 'hint': 'Spell the word: CHAIR'},
      {'word': 'SHEEP', 'hint': 'Spell the word: SHEEP'},
      {'word': 'WHALE', 'hint': 'Spell the word: WHALE'},
      {'word': 'KNIGHT', 'hint': 'Spell the word: KNIGHT'},
      {'word': 'RING', 'hint': 'Spell the word: RING'},
      {'word': 'BELL', 'hint': 'Spell the word: BELL'},
      {'word': 'LAMP', 'hint': 'Spell the word: LAMP'},
    ];

    for (int i = 0; i < lvl4Writing.length; i++) {
      final item = lvl4Writing[i];
      exercises.add(ExerciseModel(
        id: '${lvl4}_writing_${i + 1}',
        levelId: lvl4,
        skill: 'writing',
        type: 'word_arrange',
        promptText: item['hint'] as String,
        audioText: item['word'] as String,
        optionsJson: jsonEncode([]),
        correctAnswer: item['word'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // =========================================================================
    // KIDS TRACK: LEVEL 5 — LETTER COMBINATIONS & ADVANCED PHONICS [UNITS 1–8]
    // =========================================================================
    const lvl5 = 'kids_lvl_5';

    // 1. Level 5 Listening Exercises (Advanced Phonics Units 1–8)
    final lvl5Listening = [
      // Unit 1: R-Controlled (ar, or)
      {'prompt': 'Listen to the R-controlled sound /ɑːr/ "ar": Which vehicle matches?', 'audio': 'Car', 'ans': 'Car', 'opts': ['Car', 'Star', 'Park', 'Farm']},
      {'prompt': 'Listen to the R-controlled sound /ɔːr/ "or": Which farm friend matches?', 'audio': 'Horse', 'ans': 'Horse', 'opts': ['Horse', 'Corn', 'Car', 'Star']},
      {'prompt': 'Listen to the R-controlled sound /ɑːr/ "ar": Which green land matches?', 'audio': 'Farm', 'ans': 'Farm', 'opts': ['Farm', 'Corn', 'Horse', 'Park']},

      // Unit 2: R-Controlled (er, ir, ur)
      {'prompt': 'Listen to the R-controlled sound /ɜːr/ "ir": Which singing friend matches?', 'audio': 'Bird', 'ans': 'Bird', 'opts': ['Bird', 'Girl', 'Turtle', 'Nurse']},
      {'prompt': 'Listen to the R-controlled sound /ɜːr/ "ur": Which slow reptile matches?', 'audio': 'Turtle', 'ans': 'Turtle', 'opts': ['Turtle', 'Purse', 'Nurse', 'Bird']},
      {'prompt': 'Listen to the R-controlled sound /ɜːr/ "ur": Which medical helper matches?', 'audio': 'Nurse', 'ans': 'Nurse', 'opts': ['Nurse', 'Purse', 'Girl', 'Turtle']},

      // Unit 3: Diphthongs (oi, oy)
      {'prompt': 'Listen to the Diphthong sound /ɔɪ/ "oi": Which shiny coin matches?', 'audio': 'Coin', 'ans': 'Coin', 'opts': ['Coin', 'Point', 'Boil', 'Boy']},
      {'prompt': 'Listen to the Diphthong sound /ɔɪ/ "oy": Which playful item matches?', 'audio': 'Toy', 'ans': 'Toy', 'opts': ['Toy', 'Boy', 'Royal', 'Coin']},
      {'prompt': 'Listen to the Diphthong sound /ɔɪ/ "oy": Which noble palace word matches?', 'audio': 'Royal', 'ans': 'Royal', 'opts': ['Royal', 'Boil', 'Point', 'Toy']},

      // Unit 4: Diphthongs (ou, ow)
      {'prompt': 'Listen to the Diphthong sound /aʊ/ "ou": Which cozy home matches?', 'audio': 'House', 'ans': 'House', 'opts': ['House', 'Mouse', 'Cloud', 'Cow']},
      {'prompt': 'Listen to the Diphthong sound /aʊ/ "ow": Which night bird matches?', 'audio': 'Owl', 'ans': 'Owl', 'opts': ['Owl', 'Cow', 'Town', 'House']},
      {'prompt': 'Listen to the Diphthong sound /aʊ/ "ou": Which fluffy sky shape matches?', 'audio': 'Cloud', 'ans': 'Cloud', 'opts': ['Cloud', 'Mouse', 'Town', 'Cow']},

      // Unit 5: Variant Vowels (oo, au, aw)
      {'prompt': 'Listen to the Variant Vowel sound /ʊ/ "oo": Which reading friend matches?', 'audio': 'Book', 'ans': 'Book', 'opts': ['Book', 'Moon', 'Spoon', 'Saw']},
      {'prompt': 'Listen to the Variant Vowel sound /ɔː/ "aw": Which woodworking tool matches?', 'audio': 'Saw', 'ans': 'Saw', 'opts': ['Saw', 'Claw', 'Straw', 'Book']},
      {'prompt': 'Listen to the Variant Vowel sound /ɔː/ "aw": Which drink helper matches?', 'audio': 'Straw', 'ans': 'Straw', 'opts': ['Straw', 'Claw', 'Moon', 'Spoon']},

      // Unit 6: Soft c & Soft g (ce, ci, cy, ge, gi, dge)
      {'prompt': 'Listen to the Soft c sound /s/ "ci": Which big town matches?', 'audio': 'City', 'ans': 'City', 'opts': ['City', 'Pencil', 'Gem', 'Bridge']},
      {'prompt': 'Listen to the Soft c sound /s/ "ci": Which writing tool matches?', 'audio': 'Pencil', 'ans': 'Pencil', 'opts': ['Pencil', 'City', 'Badge', 'Giraffe']},
      {'prompt': 'Listen to the Soft g sound /dʒ/ "dge": Which river crossing matches?', 'audio': 'Bridge', 'ans': 'Bridge', 'opts': ['Bridge', 'Badge', 'Gem', 'City']},

      // Unit 7: Silent & Tricky Letters (kn, wr, mb, gh, ey)
      {'prompt': 'Listen to the Silent w /r/ "wr": Which gift wrapping action matches?', 'audio': 'Wrap', 'ans': 'Wrap', 'opts': ['Wrap', 'Knight', 'Comb', 'Ghost']},
      {'prompt': 'Listen to the Silent b /m/ "mb": Which hair grooming helper matches?', 'audio': 'Comb', 'ans': 'Comb', 'opts': ['Comb', 'Lamb', 'Ghost', 'Wrap']},
      {'prompt': 'Listen to the Tricky gh /ɡ/: Which friendly white character matches?', 'audio': 'Ghost', 'ans': 'Ghost', 'opts': ['Ghost', 'Comb', 'Key', 'Wrap']},

      // Unit 8: Stories Sounds
      {'prompt': 'Listen to the sound from the Farm story: Which friend munches sweet corn?', 'audio': 'Horse', 'ans': 'Horse', 'opts': ['Horse', 'Bird', 'Cloud', 'City']},
      {'prompt': 'Listen to the sound from Toy Town: What made the boy jump with joy?', 'audio': 'Toy', 'ans': 'Toy', 'opts': ['Toy', 'Coin', 'Crown', 'Book']},
      {'prompt': 'Listen to the sound from Knight Bridge: Who crossed the river to the castle?', 'audio': 'Knight', 'ans': 'Knight', 'opts': ['Knight', 'Bridge', 'Badge', 'Horse']},
    ];

    for (int i = 0; i < lvl5Listening.length; i++) {
      final item = lvl5Listening[i];
      exercises.add(ExerciseModel(
        id: '${lvl5}_listening_${i + 1}',
        levelId: lvl5,
        skill: 'listening',
        type: 'audio_choice',
        promptText: item['prompt'] as String,
        audioText: item['audio'] as String,
        optionsJson: jsonEncode(item['opts']),
        correctAnswer: item['ans'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // 2. Level 5 Reading Exercises (Advanced Phonics Units 1–8)
    final lvl5Reading = [
      // Unit 1: R-Controlled
      {'prompt': 'Blend the R-controlled sound:\nf + arm = ___', 'audio': 'Farm', 'ans': 'farm', 'opts': ['farm', 'park', 'star', 'car']},
      {'prompt': 'Blend the R-controlled sound:\nc + orn = ___', 'audio': 'Corn', 'ans': 'corn', 'opts': ['corn', 'horn', 'born', 'farm']},
      {'prompt': 'Circle the R-controlled sound:\np___k (park)', 'audio': 'Park', 'ans': 'ar', 'opts': ['ar', 'or', 'er']},

      // Unit 2: R-Controlled
      {'prompt': 'Blend the R-controlled sound:\nb + ird = ___', 'audio': 'Bird', 'ans': 'bird', 'opts': ['bird', 'girl', 'nurse', 'purse']},
      {'prompt': 'Blend the R-controlled sound:\nt + urtle = ___', 'audio': 'Turtle', 'ans': 'turtle', 'opts': ['turtle', 'purse', 'nurse', 'bird']},
      {'prompt': 'Circle the R-controlled sound:\ng___l (girl)', 'audio': 'Girl', 'ans': 'ir', 'opts': ['ir', 'ur', 'er']},

      // Unit 3: Diphthongs
      {'prompt': 'Blend the Diphthong sound:\nc + oin = ___', 'audio': 'Coin', 'ans': 'coin', 'opts': ['coin', 'point', 'boil', 'boy']},
      {'prompt': 'Blend the Diphthong sound:\nb + oy = ___', 'audio': 'Boy', 'ans': 'boy', 'opts': ['boy', 'toy', 'royal', 'joy']},
      {'prompt': 'Circle the matching Diphthong:\np___nt (point)', 'audio': 'Point', 'ans': 'oi', 'opts': ['oi', 'oy', 'ou']},

      // Unit 4: Diphthongs
      {'prompt': 'Blend the Diphthong sound:\nh + ouse = ___', 'audio': 'House', 'ans': 'house', 'opts': ['house', 'mouse', 'cloud', 'town']},
      {'prompt': 'Blend the Diphthong sound:\nc + loud = ___', 'audio': 'Cloud', 'ans': 'cloud', 'opts': ['cloud', 'cow', 'owl', 'town']},
      {'prompt': 'Circle the matching Diphthong:\n___l (owl)', 'audio': 'Owl', 'ans': 'ow', 'opts': ['ow', 'ou', 'oi']},

      // Unit 5: Variant Vowels
      {'prompt': 'Blend the Variant Vowel sound:\nb + ook = ___', 'audio': 'Book', 'ans': 'book', 'opts': ['book', 'moon', 'spoon', 'saw']},
      {'prompt': 'Blend the Variant Vowel sound:\ns + traw = ___', 'audio': 'Straw', 'ans': 'straw', 'opts': ['straw', 'claw', 'saw', 'moon']},
      {'prompt': 'Circle the matching Variant Vowel:\ncl___ (claw)', 'audio': 'Claw', 'ans': 'aw', 'opts': ['aw', 'au', 'oo']},

      // Unit 6: Soft c & Soft g
      {'prompt': 'Blend the Soft c sound:\nc + ity = ___', 'audio': 'City', 'ans': 'city', 'opts': ['city', 'pencil', 'gem', 'bridge']},
      {'prompt': 'Blend the Soft g sound:\ng + em = ___', 'audio': 'Gem', 'ans': 'gem', 'opts': ['gem', 'giraffe', 'bridge', 'badge']},
      {'prompt': 'Circle the Soft c letter:\npen___il (pencil)', 'audio': 'Pencil', 'ans': 'c', 'opts': ['c', 's', 'k']},

      // Unit 7: Silent & Tricky Letters
      {'prompt': 'Blend the Silent Pair sound:\nwr + ap = ___', 'audio': 'Wrap', 'ans': 'wrap', 'opts': ['wrap', 'knight', 'comb', 'ghost']},
      {'prompt': 'Blend the Silent Pair sound:\nc + omb = ___', 'audio': 'Comb', 'ans': 'comb', 'opts': ['comb', 'lamb', 'ghost', 'wrap']},
      {'prompt': 'Circle the tricky letter:\n___ost (ghost)', 'audio': 'Ghost', 'ans': 'gh', 'opts': ['gh', 'g', 'h']},

      // Unit 8: Stories Comprehension
      {'prompt': 'Story Question: Who eats sweet yellow corn on the farm?', 'audio': 'Horse', 'ans': 'Horse', 'opts': ['Horse', 'Owl', 'Mouse', 'Turtle']},
      {'prompt': 'Story Question: What did the happy boy buy in the royal town?', 'audio': 'Toy', 'ans': 'Toy', 'opts': ['Toy', 'Book', 'Coin', 'Comb']},
      {'prompt': 'Story Question: Who rode across the stone bridge to the castle?', 'audio': 'Knight', 'ans': 'Knight', 'opts': ['Knight', 'Ghost', 'Nurse', 'Girl']},
    ];

    for (int i = 0; i < lvl5Reading.length; i++) {
      final item = lvl5Reading[i];
      exercises.add(ExerciseModel(
        id: '${lvl5}_reading_${i + 1}',
        levelId: lvl5,
        skill: 'reading',
        type: 'passage_quiz',
        promptText: item['prompt'] as String,
        audioText: item['audio'] as String,
        optionsJson: jsonEncode(item['opts']),
        correctAnswer: item['ans'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // 3. Level 5 Speaking Exercises (Phonics Sentences Units 1–8)
    final lvl5Speaking = [
      {'prompt': 'Read aloud clearly: "A brown horse runs through the green farm and eats sweet corn."', 'audio': 'Horse', 'ans': 'A brown horse runs through the green farm and eats sweet corn.'},
      {'prompt': 'Say the sentence: "The little bird sings high in the tree for the cheerful girl."', 'audio': 'Bird', 'ans': 'The little bird sings high in the tree for the cheerful girl.'},
      {'prompt': 'Pronounce clearly: "A green turtle walks slowly toward the friendly nurse."', 'audio': 'Turtle', 'ans': 'A green turtle walks slowly toward the friendly nurse.'},
      {'prompt': 'Say aloud: "Find a shiny gold coin and buy a royal toy for the boy."', 'audio': 'Coin', 'ans': 'Find a shiny gold coin and buy a royal toy for the boy.'},
      {'prompt': 'Read aloud clearly: "A fluffy white cloud floats above the cozy red house."', 'audio': 'House', 'ans': 'A fluffy white cloud floats above the cozy red house.'},
      {'prompt': 'Say the sentence: "The wise brown owl flies softly over the sleeping town."', 'audio': 'Owl', 'ans': 'The wise brown owl flies softly over the sleeping town.'},
      {'prompt': 'Pronounce clearly: "Read a magical storybook under the glowing white moon."', 'audio': 'Book', 'ans': 'Read a magical storybook under the glowing white moon.'},
      {'prompt': 'Say aloud: "Sip sweet fruit juice with a yellow straw from the cup."', 'audio': 'Straw', 'ans': 'Sip sweet fruit juice with a yellow straw from the cup.'},
      {'prompt': 'Read aloud clearly: "Visit the beautiful city and draw with a sharp pencil."', 'audio': 'Pencil', 'ans': 'Visit the beautiful city and draw with a sharp pencil.'},
      {'prompt': 'Say the sentence: "A shiny purple gem sparkles on the ancient wooden bridge."', 'audio': 'Bridge', 'ans': 'A shiny purple gem sparkles on the ancient wooden bridge.'},
      {'prompt': 'Pronounce clearly: "Wrap the warm gift and comb your hair before school."', 'audio': 'Wrap', 'ans': 'Wrap the warm gift and comb your hair before school.'},
      {'prompt': 'Say aloud: "A friendly little ghost holds a silver key to the castle."', 'audio': 'Ghost', 'ans': 'A friendly little ghost holds a silver key to the castle.'},
      {'prompt': 'Read aloud clearly: "Park the blue car next to the tall corn field on the farm."', 'audio': 'Farm', 'ans': 'Park the blue car next to the tall corn field on the farm.'},
      {'prompt': 'Say the sentence: "Drop the coin into the purse and smile with pure joy."', 'audio': 'Purse', 'ans': 'Drop the coin into the purse and smile with pure joy.'},
      {'prompt': 'Pronounce clearly: "Look at the kitten\'s tiny claw and turn the page of your book."', 'audio': 'Claw', 'ans': 'Look at the kitten\'s tiny claw and turn the page of your book.'},
      {'prompt': 'Say aloud: "The brave knight wears a shiny badge and crosses the river bridge."', 'audio': 'Knight', 'ans': 'The brave knight wears a shiny badge and crosses the river bridge.'},
    ];

    for (int i = 0; i < lvl5Speaking.length; i++) {
      final item = lvl5Speaking[i];
      exercises.add(ExerciseModel(
        id: '${lvl5}_speaking_${i + 1}',
        levelId: lvl5,
        skill: 'speaking',
        type: 'speech_match',
        promptText: item['prompt'] as String,
        audioText: item['audio'] as String,
        optionsJson: jsonEncode([item['ans']]),
        correctAnswer: item['ans'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // 4. Level 5 Writing Exercises (Advanced Word Builder Units 1–8)
    final lvl5Writing = [
      {'word': 'FARM', 'hint': 'Spell the word: FARM'},
      {'word': 'HORSE', 'hint': 'Spell the word: HORSE'},
      {'word': 'BIRD', 'hint': 'Spell the word: BIRD'},
      {'word': 'TURTLE', 'hint': 'Spell the word: TURTLE'},
      {'word': 'COIN', 'hint': 'Spell the word: COIN'},
      {'word': 'HOUSE', 'hint': 'Spell the word: HOUSE'},
      {'word': 'CLOUD', 'hint': 'Spell the word: CLOUD'},
      {'word': 'BOOK', 'hint': 'Spell the word: BOOK'},
      {'word': 'CITY', 'hint': 'Spell the word: CITY'},
      {'word': 'BRIDGE', 'hint': 'Spell the word: BRIDGE'},
      {'word': 'GHOST', 'hint': 'Spell the word: GHOST'},
      {'word': 'KNIGHT', 'hint': 'Spell the word: KNIGHT'},
    ];

    for (int i = 0; i < lvl5Writing.length; i++) {
      final item = lvl5Writing[i];
      exercises.add(ExerciseModel(
        id: '${lvl5}_writing_${i + 1}',
        levelId: lvl5,
        skill: 'writing',
        type: 'word_arrange',
        promptText: item['hint'] as String,
        audioText: item['word'] as String,
        optionsJson: jsonEncode([]),
        correctAnswer: item['word'] as String,
        orderIndex: i + 1,
        createdAt: now,
        updatedAt: now,
      ));
    }

    return exercises;
  }
}
