import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/offline_speech_service.dart';
import '../../../../core/widgets/tactile_press.dart';
import '../../../../data/models/level_model.dart';
import '../../../providers/app_providers.dart';

class PhonicsLetterInfo {
  final String letter;
  final String upper;
  final String lower;
  final String sound;
  final String word;
  final String arabic;
  final String shortWord;
  final String sentence;

  const PhonicsLetterInfo({
    required this.letter,
    required this.upper,
    required this.lower,
    required this.sound,
    required this.word,
    this.arabic = '',
    required this.shortWord,
    required this.sentence,
  });
}

class LetterTracingSketchScreen extends ConsumerStatefulWidget {
  final LevelModel? level;
  final int initialLetterIndex;

  const LetterTracingSketchScreen({
    super.key,
    this.level,
    this.initialLetterIndex = 0,
  });

  @override
  ConsumerState<LetterTracingSketchScreen> createState() =>
      _LetterTracingSketchScreenState();
}

class _LetterTracingSketchScreenState
    extends ConsumerState<LetterTracingSketchScreen>
    with TickerProviderStateMixin {
  final OfflineSpeechService _speechService = OfflineSpeechService();

  static const List<PhonicsLetterInfo> alphabetData = [
    PhonicsLetterInfo(letter: 'Aa', upper: 'A', lower: 'a', sound: '/æ/ "a-a"', word: 'Apple', shortWord: 'ANT', sentence: 'An ant eats a red apple.'),
    PhonicsLetterInfo(letter: 'Bb', upper: 'B', lower: 'b', sound: '/b/ "buh"', word: 'Bear', shortWord: 'BALL', sentence: 'The big bear kicks a bright ball.'),
    PhonicsLetterInfo(letter: 'Cc', upper: 'C', lower: 'c', sound: '/k/ "kuh"', word: 'Cat', shortWord: 'CAR', sentence: 'The cute cat rides in a red car.'),
    PhonicsLetterInfo(letter: 'Dd', upper: 'D', lower: 'd', sound: '/d/ "duh"', word: 'Dog', shortWord: 'DUCK', sentence: 'A happy dog plays with a yellow duck.'),
    PhonicsLetterInfo(letter: 'Ee', upper: 'E', lower: 'e', sound: '/ɛ/ "eh"', word: 'Elephant', shortWord: 'EGG', sentence: 'The blue elephant sees a speckled egg.'),
    PhonicsLetterInfo(letter: 'Ff', upper: 'F', lower: 'f', sound: '/f/ "fff"', word: 'Fish', shortWord: 'FROG', sentence: 'A friendly fish swims past a green frog.'),
    PhonicsLetterInfo(letter: 'Gg', upper: 'G', lower: 'g', sound: '/g/ "guh"', word: 'Goat', shortWord: 'GIFT', sentence: 'The little goat opens a bright gift.'),
    PhonicsLetterInfo(letter: 'Hh', upper: 'H', lower: 'h', sound: '/h/ "hhh"', word: 'Hat', shortWord: 'HORSE', sentence: 'A brown horse stands near the house.'),
    PhonicsLetterInfo(letter: 'Ii', upper: 'I', lower: 'i', sound: '/ɪ/ "ih"', word: 'Igloo', shortWord: 'INK', sentence: 'An insect rests inside the cool igloo.'),
    PhonicsLetterInfo(letter: 'Jj', upper: 'J', lower: 'j', sound: '/dʒ/ "juh"', word: 'Jam', shortWord: 'JET', sentence: 'Sweet strawberry jam flies on a fast jet.'),
    PhonicsLetterInfo(letter: 'Kk', upper: 'K', lower: 'k', sound: '/k/ "kuh"', word: 'Key', shortWord: 'KITE', sentence: 'The kangaroo holds a golden key and a kite.'),
    PhonicsLetterInfo(letter: 'Ll', upper: 'L', lower: 'l', sound: '/l/ "lll"', word: 'Lion', shortWord: 'LEAF', sentence: 'The little lion likes a fresh yellow lemon.'),
    PhonicsLetterInfo(letter: 'Mm', upper: 'M', lower: 'm', sound: '/m/ "mmm"', word: 'Monkey', shortWord: 'MOON', sentence: 'A playful monkey waves at the glowing moon.'),
    PhonicsLetterInfo(letter: 'Nn', upper: 'N', lower: 'n', sound: '/n/ "nnn"', word: 'Nest', shortWord: 'NUT', sentence: 'Three tiny eggs sit in a cozy nest beside a nut.'),
    PhonicsLetterInfo(letter: 'Oo', upper: 'O', lower: 'o', sound: '/ɒ/ "ah"', word: 'Octopus', shortWord: 'OX', sentence: 'A purple octopus smiles at a tall ostrich.'),
    PhonicsLetterInfo(letter: 'Pp', upper: 'P', lower: 'p', sound: '/p/ "puh"', word: 'Panda', shortWord: 'PEN', sentence: 'The polite panda picks a juicy peach.'),
    PhonicsLetterInfo(letter: 'Qq', upper: 'Q', lower: 'q', sound: '/kw/ "kwuh"', word: 'Queen', shortWord: 'QUILT', sentence: 'The kind queen sews a colorful quilt.'),
    PhonicsLetterInfo(letter: 'Rr', upper: 'R', lower: 'r', sound: '/r/ "rrr"', word: 'Rabbit', shortWord: 'ROBOT', sentence: 'A white rabbit waves to a smiling robot.'),
    PhonicsLetterInfo(letter: 'Ss', upper: 'S', lower: 's', sound: '/s/ "sss"', word: 'Sun', shortWord: 'SEAL', sentence: 'The warm sun shines on a silly seal.'),
    PhonicsLetterInfo(letter: 'Tt', upper: 'T', lower: 't', sound: '/t/ "tuh"', word: 'Tiger', shortWord: 'TENT', sentence: 'A tiny tiger and a turtle camp by a tent.'),
    PhonicsLetterInfo(letter: 'Uu', upper: 'U', lower: 'u', sound: '/ʌ/ "uh"', word: 'Umbrella', shortWord: 'UP', sentence: 'Hold the bright umbrella high up in the rain.'),
    PhonicsLetterInfo(letter: 'Vv', upper: 'V', lower: 'v', sound: '/v/ "vvv"', word: 'Van', shortWord: 'VEST', sentence: 'The blue van carries a wooden violin.'),
    PhonicsLetterInfo(letter: 'Ww', upper: 'W', lower: 'w', sound: '/w/ "wuh"', word: 'Watch', shortWord: 'WEB', sentence: 'Check your watch and drink cool water.'),
    PhonicsLetterInfo(letter: 'Xx', upper: 'X', lower: 'x', sound: '/ks/', word: 'Xylophone', shortWord: 'FOX', sentence: 'Play the xylophone and put six blocks in a box.'),
    PhonicsLetterInfo(letter: 'Yy', upper: 'Y', lower: 'y', sound: '/j/ "yuh"', word: 'Yo-yo', shortWord: 'YAK', sentence: 'Spin the red yo-yo in the sunny yard.'),
    PhonicsLetterInfo(letter: 'Zz', upper: 'Z', lower: 'z', sound: '/z/ "zzz"', word: 'Zebra', shortWord: 'ZOO', sentence: 'A striped zebra runs zigzag at the zoo.'),
  ];

  static const List<PhonicsLetterInfo> lvl2CvcData = [
    PhonicsLetterInfo(letter: 'RAM', upper: 'RAM', lower: 'ram', sound: '/æm/ "am"', word: 'Ram', shortWord: 'RAM', sentence: 'The woolly ram likes sweet red jam.'),
    PhonicsLetterInfo(letter: 'JAM', upper: 'JAM', lower: 'jam', sound: '/æm/ "am"', word: 'Jam', shortWord: 'JAM', sentence: 'The woolly ram likes sweet red jam.'),
    PhonicsLetterInfo(letter: 'FAN', upper: 'FAN', lower: 'fan', sound: '/æn/ "an"', word: 'Fan', shortWord: 'FAN', sentence: 'A cool fan sits beside a pan and a can.'),
    PhonicsLetterInfo(letter: 'PAN', upper: 'PAN', lower: 'pan', sound: '/æn/ "an"', word: 'Pan', shortWord: 'PAN', sentence: 'A cool fan sits beside a pan and a can.'),
    PhonicsLetterInfo(letter: 'CAN', upper: 'CAN', lower: 'can', sound: '/æn/ "an"', word: 'Can', shortWord: 'CAN', sentence: 'The orange cat ran past the blue can.'),
    PhonicsLetterInfo(letter: 'CAT', upper: 'CAT', lower: 'cat', sound: '/æt/ "at"', word: 'Cat', shortWord: 'CAT', sentence: 'The orange cat ran past the blue can.'),
    PhonicsLetterInfo(letter: 'BAG', upper: 'BAG', lower: 'bag', sound: '/æg/ "ag"', word: 'Bag', shortWord: 'BAG', sentence: 'Dad packs a bright bag with a tag.'),
    PhonicsLetterInfo(letter: 'CAP', upper: 'CAP', lower: 'cap', sound: '/æp/ "ap"', word: 'Cap', shortWord: 'CAP', sentence: 'Put on your blue cap and open the map.'),
    PhonicsLetterInfo(letter: 'MAP', upper: 'MAP', lower: 'map', sound: '/æp/ "ap"', word: 'Map', shortWord: 'MAP', sentence: 'Put on your blue cap and open the map.'),
    PhonicsLetterInfo(letter: 'BAT', upper: 'BAT', lower: 'bat', sound: '/æt/ "at"', word: 'Bat', shortWord: 'BAT', sentence: 'A gray rat wears a red hat near a bat.'),
    PhonicsLetterInfo(letter: 'RAT', upper: 'RAT', lower: 'rat', sound: '/æt/ "at"', word: 'Rat', shortWord: 'RAT', sentence: 'A gray rat wears a red hat near a bat.'),
    PhonicsLetterInfo(letter: 'HAT', upper: 'HAT', lower: 'hat', sound: '/æt/ "at"', word: 'Hat', shortWord: 'HAT', sentence: 'A gray rat wears a red hat near a bat.'),
    PhonicsLetterInfo(letter: 'WEB', upper: 'WEB', lower: 'web', sound: '/ɛb/ "eb"', word: 'Web', shortWord: 'WEB', sentence: 'A silver web shines above a speckled egg.'),
    PhonicsLetterInfo(letter: 'EGG', upper: 'EGG', lower: 'egg', sound: '/ɛ/ "eh"', word: 'Egg', shortWord: 'EGG', sentence: 'A silver web shines above a speckled egg.'),
    PhonicsLetterInfo(letter: 'JET', upper: 'JET', lower: 'jet', sound: '/ɛt/ "et"', word: 'Jet', shortWord: 'JET', sentence: 'A red jet zooms past the green net.'),
    PhonicsLetterInfo(letter: 'NET', upper: 'NET', lower: 'net', sound: '/ɛt/ "et"', word: 'Net', shortWord: 'NET', sentence: 'A red jet zooms past the green net.'),
    PhonicsLetterInfo(letter: 'HEN', upper: 'HEN', lower: 'hen', sound: '/ɛn/ "en"', word: 'Hen', shortWord: 'HEN', sentence: 'The brown hen rests on a cozy bed.'),
    PhonicsLetterInfo(letter: 'BED', upper: 'BED', lower: 'bed', sound: '/ɛd/ "ed"', word: 'Bed', shortWord: 'BED', sentence: 'The brown hen rests on a cozy bed.'),
    PhonicsLetterInfo(letter: 'BIB', upper: 'BIB', lower: 'bib', sound: '/ɪb/ "ib"', word: 'Bib', shortWord: 'BIB', sentence: 'The baby has a star bib and a shiny pen nib.'),
    PhonicsLetterInfo(letter: 'ZIP', upper: 'ZIP', lower: 'zip', sound: '/ɪp/ "ip"', word: 'Zip', shortWord: 'ZIP', sentence: 'Pull up the golden zip and take a small sip.'),
    PhonicsLetterInfo(letter: 'KID', upper: 'KID', lower: 'kid', sound: '/ɪd/ "id"', word: 'Kid', shortWord: 'KID', sentence: 'The happy kid lifts a lid and sees a pink pig.'),
    PhonicsLetterInfo(letter: 'LID', upper: 'LID', lower: 'lid', sound: '/ɪd/ "id"', word: 'Lid', shortWord: 'LID', sentence: 'The happy kid lifts a lid and sees a pink pig.'),
    PhonicsLetterInfo(letter: 'PIG', upper: 'PIG', lower: 'pig', sound: '/ɪg/ "ig"', word: 'Pig', shortWord: 'PIG', sentence: 'The happy kid lifts a lid and sees a pink pig.'),
    PhonicsLetterInfo(letter: 'NIB', upper: 'NIB', lower: 'nib', sound: '/ɪb/ "ib"', word: 'Nib', shortWord: 'NIB', sentence: 'The baby has a star bib and a shiny pen nib.'),
    PhonicsLetterInfo(letter: 'PIN', upper: 'PIN', lower: 'pin', sound: '/ɪn/ "in"', word: 'Pin', shortWord: 'PIN', sentence: 'See the dolphin fin and drop paper in the green bin.'),
    PhonicsLetterInfo(letter: 'FIN', upper: 'FIN', lower: 'fin', sound: '/ɪn/ "in"', word: 'Fin', shortWord: 'FIN', sentence: 'See the dolphin fin and drop paper in the green bin.'),
    PhonicsLetterInfo(letter: 'FIG', upper: 'FIG', lower: 'fig', sound: '/ɪg/ "ig"', word: 'Fig', shortWord: 'FIG', sentence: 'Eat a sweet purple fig while wearing a rainbow wig.'),
    PhonicsLetterInfo(letter: 'WIG', upper: 'WIG', lower: 'wig', sound: '/ɪg/ "ig"', word: 'Wig', shortWord: 'WIG', sentence: 'Eat a sweet purple fig while wearing a rainbow wig.'),
    PhonicsLetterInfo(letter: 'BIN', upper: 'BIN', lower: 'bin', sound: '/ɪn/ "in"', word: 'Bin', shortWord: 'BIN', sentence: 'See the dolphin fin and drop paper in the green bin.'),
    PhonicsLetterInfo(letter: 'SIX', upper: 'SIX', lower: 'six', sound: '/ɪks/ "ix"', word: 'Six', shortWord: 'SIX', sentence: 'Roll a red six and sit still to win!'),
    PhonicsLetterInfo(letter: 'POT', upper: 'POT', lower: 'pot', sound: '/ɒt/ "ot"', word: 'Pot', shortWord: 'POT', sentence: 'The purple octopus watches a hot red pot.'),
    PhonicsLetterInfo(letter: 'TOP', upper: 'TOP', lower: 'top', sound: '/ɒp/ "op"', word: 'Top', shortWord: 'TOP', sentence: 'Spin the bright top, grab a mop, and hop!'),
    PhonicsLetterInfo(letter: 'MOP', upper: 'MOP', lower: 'mop', sound: '/ɒp/ "op"', word: 'Mop', shortWord: 'MOP', sentence: 'Spin the bright top, grab a mop, and hop!'),
    PhonicsLetterInfo(letter: 'HOP', upper: 'HOP', lower: 'hop', sound: '/ɒp/ "op"', word: 'Hop', shortWord: 'HOP', sentence: 'Spin the bright top, grab a mop, and hop!'),
    PhonicsLetterInfo(letter: 'POP', upper: 'POP', lower: 'pop', sound: '/ɒp/ "op"', word: 'Pop', shortWord: 'POP', sentence: 'Spin the bright top, grab a mop, and hop!'),
    PhonicsLetterInfo(letter: 'BUG', upper: 'BUG', lower: 'bug', sound: '/ʌg/ "ug"', word: 'Bug', shortWord: 'BUG', sentence: 'A red bug sits on a rug near a yellow mug.'),
    PhonicsLetterInfo(letter: 'RUG', upper: 'RUG', lower: 'rug', sound: '/ʌg/ "ug"', word: 'Rug', shortWord: 'RUG', sentence: 'A red bug sits on a rug near a yellow mug.'),
    PhonicsLetterInfo(letter: 'MUG', upper: 'MUG', lower: 'mug', sound: '/ʌg/ "ug"', word: 'Mug', shortWord: 'MUG', sentence: 'A red bug sits on a rug near a yellow mug.'),
    PhonicsLetterInfo(letter: 'JUG', upper: 'JUG', lower: 'jug', sound: '/ʌg/ "ug"', word: 'Jug', shortWord: 'JUG', sentence: 'Pour water from the jug into a cup for the pup.'),
    PhonicsLetterInfo(letter: 'CUP', upper: 'CUP', lower: 'cup', sound: '/ʌp/ "up"', word: 'Cup', shortWord: 'CUP', sentence: 'Pour water from the jug into a cup for the pup.'),
    PhonicsLetterInfo(letter: 'PUP', upper: 'PUP', lower: 'pup', sound: '/ʌp/ "up"', word: 'Pup', shortWord: 'PUP', sentence: 'The playful pup runs in soft mud and smiles.'),
    PhonicsLetterInfo(letter: 'NUT', upper: 'NUT', lower: 'nut', sound: '/ʌt/ "ut"', word: 'Nut', shortWord: 'NUT', sentence: 'Find a brown nut beside the little straw hut.'),
    PhonicsLetterInfo(letter: 'HUT', upper: 'HUT', lower: 'hut', sound: '/ʌt/ "ut"', word: 'Hut', shortWord: 'HUT', sentence: 'Find a brown nut beside the little straw hut.'),
    PhonicsLetterInfo(letter: 'TUB', upper: 'TUB', lower: 'tub', sound: '/ʌb/ "ub"', word: 'Tub', shortWord: 'TUB', sentence: 'The cute cub plays with a yellow sub in the tub.'),
    PhonicsLetterInfo(letter: 'CUB', upper: 'CUB', lower: 'cub', sound: '/ʌb/ "ub"', word: 'Cub', shortWord: 'CUB', sentence: 'The cute cub plays with a yellow sub in the tub.'),
    PhonicsLetterInfo(letter: 'SUB', upper: 'SUB', lower: 'sub', sound: '/ʌb/ "ub"', word: 'Sub', shortWord: 'SUB', sentence: 'The cute cub plays with a yellow sub in the tub.'),
    PhonicsLetterInfo(letter: 'BUN', upper: 'BUN', lower: 'bun', sound: '/ʌn/ "un"', word: 'Bun', shortWord: 'BUN', sentence: 'Eat a warm bun and run in the bright sun!'),
  ];

  static const List<PhonicsLetterInfo> lvl3LongVowelsData = [
    PhonicsLetterInfo(letter: 'CAKE', upper: 'CAKE', lower: 'cake', sound: '/eɪk/ "ayk"', word: 'Cake', shortWord: 'CAKE', sentence: 'Let us bake a sweet cake beside the blue lake.'),
    PhonicsLetterInfo(letter: 'LAKE', upper: 'LAKE', lower: 'lake', sound: '/eɪk/ "ayk"', word: 'Lake', shortWord: 'LAKE', sentence: 'Let us bake a sweet cake beside the blue lake.'),
    PhonicsLetterInfo(letter: 'GAME', upper: 'GAME', lower: 'game', sound: '/eɪm/ "aym"', word: 'Game', shortWord: 'GAME', sentence: 'Play a fun game near the wooden garden gate.'),
    PhonicsLetterInfo(letter: 'GATE', upper: 'GATE', lower: 'gate', sound: '/eɪt/ "ayt"', word: 'Gate', shortWord: 'GATE', sentence: 'Play a fun game near the wooden garden gate.'),
    PhonicsLetterInfo(letter: 'WAVE', upper: 'WAVE', lower: 'wave', sound: '/eɪv/ "ayv"', word: 'Wave', shortWord: 'WAVE', sentence: 'Watch the sparkling wave and pass the yellow tape.'),
    PhonicsLetterInfo(letter: 'TAPE', upper: 'TAPE', lower: 'tape', sound: '/eɪp/ "ayp"', word: 'Tape', shortWord: 'TAPE', sentence: 'Watch the sparkling wave and pass the yellow tape.'),
    PhonicsLetterInfo(letter: 'BIKE', upper: 'BIKE', lower: 'bike', sound: '/aɪk/ "ike"', word: 'Bike', shortWord: 'BIKE', sentence: 'Ride your red bike and fly a bright kite!'),
    PhonicsLetterInfo(letter: 'KITE', upper: 'KITE', lower: 'kite', sound: '/aɪt/ "ite"', word: 'Kite', shortWord: 'KITE', sentence: 'Ride your red bike and fly a bright kite!'),
    PhonicsLetterInfo(letter: 'PINE', upper: 'PINE', lower: 'pine', sound: '/aɪn/ "ine"', word: 'Pine', shortWord: 'PINE', sentence: 'Pick a green lime under the tall snowy pine.'),
    PhonicsLetterInfo(letter: 'FIVE', upper: 'FIVE', lower: 'five', sound: '/aɪv/ "ive"', word: 'Five', shortWord: 'FIVE', sentence: 'Count five busy bees flying around the golden hive.'),
    PhonicsLetterInfo(letter: 'LIME', upper: 'LIME', lower: 'lime', sound: '/aɪm/ "ime"', word: 'Lime', shortWord: 'LIME', sentence: 'Pick a green lime under the tall snowy pine.'),
    PhonicsLetterInfo(letter: 'HIVE', upper: 'HIVE', lower: 'hive', sound: '/aɪv/ "ive"', word: 'Hive', shortWord: 'HIVE', sentence: 'Count five busy bees flying around the golden hive.'),
    PhonicsLetterInfo(letter: 'BONE', upper: 'BONE', lower: 'bone', sound: '/oʊn/ "one"', word: 'Bone', shortWord: 'BONE', sentence: 'The puppy hides a white bone beside a red rose.'),
    PhonicsLetterInfo(letter: 'ROSE', upper: 'ROSE', lower: 'rose', sound: '/oʊz/ "oze"', word: 'Rose', shortWord: 'ROSE', sentence: 'The puppy hides a white bone beside a red rose.'),
    PhonicsLetterInfo(letter: 'ROPE', upper: 'ROPE', lower: 'rope', sound: '/oʊp/ "ope"', word: 'Rope', shortWord: 'ROPE', sentence: 'Tie the strong rope and walk safely home.'),
    PhonicsLetterInfo(letter: 'CUBE', upper: 'CUBE', lower: 'cube', sound: '/juːb/ "cube"', word: 'Cube', shortWord: 'CUBE', sentence: 'A cute mule looks at a colorful cube and a paint tube.'),
    PhonicsLetterInfo(letter: 'TUBE', upper: 'TUBE', lower: 'tube', sound: '/juːb/ "tube"', word: 'Tube', shortWord: 'TUBE', sentence: 'A cute mule looks at a colorful cube and a paint tube.'),
    PhonicsLetterInfo(letter: 'MULE', upper: 'MULE', lower: 'mule', sound: '/juːl/ "mule"', word: 'Mule', shortWord: 'MULE', sentence: 'A cute mule looks at a colorful cube and a paint tube.'),
    PhonicsLetterInfo(letter: 'RAIN', upper: 'RAIN', lower: 'rain', sound: '/eɪn/ "ayn"', word: 'Rain', shortWord: 'RAIN', sentence: 'The bright train speeds gently through the soft rain.'),
    PhonicsLetterInfo(letter: 'TRAIN', upper: 'TRAIN', lower: 'train', sound: '/eɪn/ "ayn"', word: 'Train', shortWord: 'TRAIN', sentence: 'The bright train speeds gently through the soft rain.'),
    PhonicsLetterInfo(letter: 'SNAIL', upper: 'SNAIL', lower: 'snail', sound: '/eɪl/ "ayl"', word: 'Snail', shortWord: 'SNAIL', sentence: 'A little snail carries a heart-sealed letter in the mail.'),
    PhonicsLetterInfo(letter: 'MAIL', upper: 'MAIL', lower: 'mail', sound: '/eɪl/ "ayl"', word: 'Mail', shortWord: 'MAIL', sentence: 'A little snail carries a heart-sealed letter in the mail.'),
    PhonicsLetterInfo(letter: 'HAY', upper: 'HAY', lower: 'hay', sound: '/eɪ/ "ay"', word: 'Hay', shortWord: 'HAY', sentence: 'Set the teacup on a blue tray beside the golden hay.'),
    PhonicsLetterInfo(letter: 'TRAY', upper: 'TRAY', lower: 'tray', sound: '/eɪ/ "ay"', word: 'Tray', shortWord: 'TRAY', sentence: 'Set the teacup on a blue tray beside the golden hay.'),
    PhonicsLetterInfo(letter: 'BEE', upper: 'BEE', lower: 'bee', sound: '/iː/ "eee"', word: 'Bee', shortWord: 'BEE', sentence: 'A happy yellow bee buzzes around the big green tree.'),
    PhonicsLetterInfo(letter: 'TREE', upper: 'TREE', lower: 'tree', sound: '/iː/ "eee"', word: 'Tree', shortWord: 'TREE', sentence: 'A happy yellow bee buzzes around the big green tree.'),
    PhonicsLetterInfo(letter: 'LEAF', upper: 'LEAF', lower: 'leaf', sound: '/iːf/ "eef"', word: 'Leaf', shortWord: 'LEAF', sentence: 'A fresh green leaf sits on top of a ripe pink peach.'),
    PhonicsLetterInfo(letter: 'PEACH', upper: 'PEACH', lower: 'peach', sound: '/iːtʃ/ "eech"', word: 'Peach', shortWord: 'PEACH', sentence: 'A fresh green leaf sits on top of a ripe pink peach.'),
    PhonicsLetterInfo(letter: 'KEY', upper: 'KEY', lower: 'key', sound: '/iː/ "ee"', word: 'Key', shortWord: 'KEY', sentence: 'The smiling monkey found a shiny golden key!'),
    PhonicsLetterInfo(letter: 'MONKEY', upper: 'MONKEY', lower: 'monkey', sound: '/iː/ "ee"', word: 'Monkey', shortWord: 'MONKEY', sentence: 'The smiling monkey found a shiny golden key!'),
    PhonicsLetterInfo(letter: 'LIGHT', upper: 'LIGHT', lower: 'light', sound: '/aɪt/ "ight"', word: 'Light', shortWord: 'LIGHT', sentence: 'Turn on the warm light during the starry night.'),
    PhonicsLetterInfo(letter: 'NIGHT', upper: 'NIGHT', lower: 'night', sound: '/aɪt/ "ight"', word: 'Night', shortWord: 'NIGHT', sentence: 'Turn on the warm light during the starry night.'),
    PhonicsLetterInfo(letter: 'PIE', upper: 'PIE', lower: 'pie', sound: '/aɪ/ "eye"', word: 'Pie', shortWord: 'PIE', sentence: 'Wear a striped tie and share a warm apple pie.'),
    PhonicsLetterInfo(letter: 'TIE', upper: 'TIE', lower: 'tie', sound: '/aɪ/ "eye"', word: 'Tie', shortWord: 'TIE', sentence: 'Wear a striped tie and share a warm apple pie.'),
    PhonicsLetterInfo(letter: 'FLY', upper: 'FLY', lower: 'fly', sound: '/aɪ/ "eye"', word: 'Fly', shortWord: 'FLY', sentence: 'Watch the little bug fly high across the rainbow sky.'),
    PhonicsLetterInfo(letter: 'SKY', upper: 'SKY', lower: 'sky', sound: '/aɪ/ "eye"', word: 'Sky', shortWord: 'SKY', sentence: 'Watch the little bug fly high across the rainbow sky.'),
    PhonicsLetterInfo(letter: 'BOAT', upper: 'BOAT', lower: 'boat', sound: '/oʊt/ "oat"', word: 'Boat', shortWord: 'BOAT', sentence: 'The white goat wears a warm coat on a wooden boat.'),
    PhonicsLetterInfo(letter: 'COAT', upper: 'COAT', lower: 'coat', sound: '/oʊt/ "oat"', word: 'Coat', shortWord: 'COAT', sentence: 'The white goat wears a warm coat on a wooden boat.'),
    PhonicsLetterInfo(letter: 'GOAT', upper: 'GOAT', lower: 'goat', sound: '/oʊt/ "oat"', word: 'Goat', shortWord: 'GOAT', sentence: 'The white goat wears a warm coat on a wooden boat.'),
    PhonicsLetterInfo(letter: 'SOAP', upper: 'SOAP', lower: 'soap', sound: '/oʊp/ "oap"', word: 'Soap', shortWord: 'SOAP', sentence: 'Wash your hands with pink soap before going out in the snow.'),
    PhonicsLetterInfo(letter: 'BOW', upper: 'BOW', lower: 'bow', sound: '/oʊ/ "oh"', word: 'Bow', shortWord: 'BOW', sentence: 'Tie a red bow and build a friend in the soft white snow.'),
    PhonicsLetterInfo(letter: 'SNOW', upper: 'SNOW', lower: 'snow', sound: '/oʊ/ "oh"', word: 'Snow', shortWord: 'SNOW', sentence: 'Tie a red bow and build a friend in the soft white snow.'),
    PhonicsLetterInfo(letter: 'BLUE', upper: 'BLUE', lower: 'blue', sound: '/uː/ "ooo"', word: 'Blue', shortWord: 'BLUE', sentence: 'Color the sky blue and stick the stars with white glue.'),
    PhonicsLetterInfo(letter: 'GLUE', upper: 'GLUE', lower: 'glue', sound: '/uː/ "ooo"', word: 'Glue', shortWord: 'GLUE', sentence: 'Color the sky blue and stick the stars with white glue.'),
    PhonicsLetterInfo(letter: 'FRUIT', upper: 'FRUIT', lower: 'fruit', sound: '/uːt/ "oot"', word: 'Fruit', shortWord: 'FRUIT', sentence: 'Pick fresh fruit from the basket to make sweet orange juice.'),
    PhonicsLetterInfo(letter: 'JUICE', upper: 'JUICE', lower: 'juice', sound: '/uːs/ "oos"', word: 'Juice', shortWord: 'JUICE', sentence: 'Pick fresh fruit from the basket to make sweet orange juice.'),
    PhonicsLetterInfo(letter: 'MOON', upper: 'MOON', lower: 'moon', sound: '/uːn/ "oon"', word: 'Moon', shortWord: 'MOON', sentence: 'The glowing moon smiles while we stir soup with a silver spoon.'),
    PhonicsLetterInfo(letter: 'SPOON', upper: 'SPOON', lower: 'spoon', sound: '/uːn/ "oon"', word: 'Spoon', shortWord: 'SPOON', sentence: 'The glowing moon smiles while we stir soup with a silver spoon.'),
  ];

  static const List<PhonicsLetterInfo> lvl4BlendsData = [
    PhonicsLetterInfo(letter: 'CLOCK', upper: 'CLOCK', lower: 'clock', sound: '/klɒk/ "kl-ock"', word: 'Clock', shortWord: 'CLOCK', sentence: 'The red clock ticks on the wall beside the blanket.'),
    PhonicsLetterInfo(letter: 'FLAG', upper: 'FLAG', lower: 'flag', sound: '/flæg/ "fl-ag"', word: 'Flag', shortWord: 'FLAG', sentence: 'The green flag waves high in the wind near the plane.'),
    PhonicsLetterInfo(letter: 'SLIDE', upper: 'SLIDE', lower: 'slide', sound: '/slaɪd/ "sl-ide"', word: 'Slide', shortWord: 'SLIDE', sentence: 'Slide down the playground slide and hold the glass.'),
    PhonicsLetterInfo(letter: 'CRAB', upper: 'CRAB', lower: 'crab', sound: '/kræb/ "kr-ab"', word: 'Crab', shortWord: 'CRAB', sentence: 'A little crab pinches bread near the blue truck.'),
    PhonicsLetterInfo(letter: 'DRUM', upper: 'DRUM', lower: 'drum', sound: '/drʌm/ "dr-um"', word: 'Drum', shortWord: 'DRUM', sentence: 'The green frog beats the loud drum on the stage.'),
    PhonicsLetterInfo(letter: 'FROG', upper: 'FROG', lower: 'frog', sound: '/frɒg/ "fr-og"', word: 'Frog', shortWord: 'FROG', sentence: 'The green frog beats the loud drum on the stage.'),
    PhonicsLetterInfo(letter: 'STAR', upper: 'STAR', lower: 'star', sound: '/stɑːr/ "st-ar"', word: 'Star', shortWord: 'STAR', sentence: 'A bright yellow star shines above the white swan.'),
    PhonicsLetterInfo(letter: 'SWAN', upper: 'SWAN', lower: 'swan', sound: '/swɒn/ "sw-on"', word: 'Swan', shortWord: 'SWAN', sentence: 'A graceful white swan swims near the garden spoon.'),
    PhonicsLetterInfo(letter: 'SPIDER', upper: 'SPIDER', lower: 'spider', sound: '/ˈspaɪdər/ "sp-ider"', word: 'Spider', shortWord: 'SPIDER', sentence: 'The clever spider spins a web on the warm sweater.'),
    PhonicsLetterInfo(letter: 'CHAIR', upper: 'CHAIR', lower: 'chair', sound: '/tʃɛər/ "ch-air"', word: 'Chair', shortWord: 'CHAIR', sentence: 'A cute yellow chick hops onto the wooden chair.'),
    PhonicsLetterInfo(letter: 'CHICK', upper: 'CHICK', lower: 'chick', sound: '/tʃɪk/ "ch-ick"', word: 'Chick', shortWord: 'CHICK', sentence: 'A cute yellow chick hops onto the wooden chair.'),
    PhonicsLetterInfo(letter: 'WATCH', upper: 'WATCH', lower: 'watch', sound: '/wɒtʃ/ "w-atch"', word: 'Watch', shortWord: 'WATCH', sentence: 'Check your watch while looking at the sea shell.'),
    PhonicsLetterInfo(letter: 'SHEEP', upper: 'SHEEP', lower: 'sheep', sound: '/ʃiːp/ "sh-eep"', word: 'Sheep', shortWord: 'SHEEP', sentence: 'A fluffy white sheep waves from the big blue ship.'),
    PhonicsLetterInfo(letter: 'SHIP', upper: 'SHIP', lower: 'ship', sound: '/ʃɪp/ "sh-ip"', word: 'Ship', shortWord: 'SHIP', sentence: 'A fluffy white sheep waves from the big blue ship.'),
    PhonicsLetterInfo(letter: 'THREE', upper: 'THREE', lower: 'three', sound: '/θriː/ "th-ree"', word: 'Three', shortWord: 'THREE', sentence: 'Three dolphins play happily near the giant whale.'),
    PhonicsLetterInfo(letter: 'WHALE', upper: 'WHALE', lower: 'whale', sound: '/weɪl/ "wh-ale"', word: 'Whale', shortWord: 'WHALE', sentence: 'Three dolphins play happily near the giant whale.'),
    PhonicsLetterInfo(letter: 'PHONE', upper: 'PHONE', lower: 'phone', sound: '/foʊn/ "ph-one"', word: 'Phone', shortWord: 'PHONE', sentence: 'Answer the ringing phone with a joyful whistle.'),
    PhonicsLetterInfo(letter: 'KNIGHT', upper: 'KNIGHT', lower: 'knight', sound: '/naɪt/ "n-ight"', word: 'Knight', shortWord: 'KNIGHT', sentence: 'The brave knight carries a floral wreath and a quilt.'),
    PhonicsLetterInfo(letter: 'LAMB', upper: 'LAMB', lower: 'lamb', sound: '/læm/ "l-am"', word: 'Lamb', shortWord: 'LAMB', sentence: 'The gentle lamb feeds beside the mother duck.'),
    PhonicsLetterInfo(letter: 'BELL', upper: 'BELL', lower: 'bell', sound: '/bɛl/ "b-ell"', word: 'Bell', shortWord: 'BELL', sentence: 'The golden bell rings across the green park pond.'),
    PhonicsLetterInfo(letter: 'RING', upper: 'RING', lower: 'ring', sound: '/rɪŋ/ "r-ing"', word: 'Ring', shortWord: 'RING', sentence: 'A sparkly ring shines as we play on the swing.'),
    PhonicsLetterInfo(letter: 'LAMP', upper: 'LAMP', lower: 'lamp', sound: '/læmp/ "l-amp"', word: 'Lamp', shortWord: 'LAMP', sentence: 'Turn on the desk lamp and buckle your leather belt.'),
  ];

  static const List<PhonicsLetterInfo> lvl5AdvancedData = [
    PhonicsLetterInfo(letter: 'FARM', upper: 'FARM', lower: 'farm', sound: '/fɑːrm/ "f-arm"', word: 'Farm', shortWord: 'FARM', sentence: 'A brown horse gallops past the barn on the sunny farm.'),
    PhonicsLetterInfo(letter: 'HORSE', upper: 'HORSE', lower: 'horse', sound: '/hɔːrs/ "h-orse"', word: 'Horse', shortWord: 'HORSE', sentence: 'The friendly horse munches sweet golden corn.'),
    PhonicsLetterInfo(letter: 'CORN', upper: 'CORN', lower: 'corn', sound: '/kɔːrn/ "k-orn"', word: 'Corn', shortWord: 'CORN', sentence: 'The friendly horse munches sweet golden corn.'),
    PhonicsLetterInfo(letter: 'BIRD', upper: 'BIRD', lower: 'bird', sound: '/bɜːrd/ "b-ird"', word: 'Bird', shortWord: 'BIRD', sentence: 'The singing bird chirps for the smiling girl.'),
    PhonicsLetterInfo(letter: 'GIRL', upper: 'GIRL', lower: 'girl', sound: '/ɡɜːrl/ "g-irl"', word: 'Girl', shortWord: 'GIRL', sentence: 'The smiling girl walks with the kind nurse.'),
    PhonicsLetterInfo(letter: 'TURTLE', upper: 'TURTLE', lower: 'turtle', sound: '/ˈtɜːrtl/ "t-urtle"', word: 'Turtle', shortWord: 'TURTLE', sentence: 'A wise little turtle crawls toward the nurse.'),
    PhonicsLetterInfo(letter: 'COIN', upper: 'COIN', lower: 'coin', sound: '/kɔɪn/ "c-oin"', word: 'Coin', shortWord: 'COIN', sentence: 'Drop a shiny coin into the purse to buy a toy.'),
    PhonicsLetterInfo(letter: 'TOY', upper: 'TOY', lower: 'toy', sound: '/tɔɪ/ "t-oy"', word: 'Toy', shortWord: 'TOY', sentence: 'The boy smiles at the royal castle toy.'),
    PhonicsLetterInfo(letter: 'HOUSE', upper: 'HOUSE', lower: 'house', sound: '/haʊs/ "h-ouse"', word: 'House', shortWord: 'HOUSE', sentence: 'A fluffy white cloud rests over the red house.'),
    PhonicsLetterInfo(letter: 'CLOUD', upper: 'CLOUD', lower: 'cloud', sound: '/klaʊd/ "cl-oud"', word: 'Cloud', shortWord: 'CLOUD', sentence: 'A fluffy white cloud rests over the red house.'),
    PhonicsLetterInfo(letter: 'OWL', upper: 'OWL', lower: 'owl', sound: '/aʊl/ "owl"', word: 'Owl', shortWord: 'OWL', sentence: 'The wise brown owl watches the quiet town at night.'),
    PhonicsLetterInfo(letter: 'BOOK', upper: 'BOOK', lower: 'book', sound: '/bʊk/ "b-ook"', word: 'Book', shortWord: 'BOOK', sentence: 'Read an exciting storybook under the silver moon.'),
    PhonicsLetterInfo(letter: 'STRAW', upper: 'STRAW', lower: 'straw', sound: '/strɔː/ "str-aw"', word: 'Straw', shortWord: 'STRAW', sentence: 'Drink refreshing fruit juice through a striped straw.'),
    PhonicsLetterInfo(letter: 'CITY', upper: 'CITY', lower: 'city', sound: '/ˈsɪti/ "c-ity"', word: 'City', shortWord: 'CITY', sentence: 'Draw the beautiful city skyline with a sharp pencil.'),
    PhonicsLetterInfo(letter: 'BRIDGE', upper: 'BRIDGE', lower: 'bridge', sound: '/brɪdʒ/ "br-idge"', word: 'Bridge', shortWord: 'BRIDGE', sentence: 'The knight crosses the ancient stone bridge.'),
    PhonicsLetterInfo(letter: 'GHOST', upper: 'GHOST', lower: 'ghost', sound: '/ɡoʊst/ "gh-ost"', word: 'Ghost', shortWord: 'GHOST', sentence: 'A cheerful friendly ghost guards the royal palace.'),
  ];

  List<PhonicsLetterInfo> get _activeItems {
    final lvlNum = widget.level?.levelNumber ?? 1;
    if (lvlNum == 2) return lvl2CvcData;
    if (lvlNum == 3) return lvl3LongVowelsData;
    if (lvlNum == 4) return lvl4BlendsData;
    if (lvlNum == 5) return lvl5AdvancedData;
    return alphabetData;
  }

  late int _currentIndex;
  bool _isWordMode = false;
  int _attemptCount = 0;
  final int _targetAttempts = 3;

  // Drawing strokes model
  final List<DrawnStroke> _strokes = [];
  List<Offset> _currentStroke = [];
  Offset? _currentPointerPos;
  bool _isBrushMode = false;
  double get _currentStrokeWidth => _isBrushMode ? 20.0 : 5.5;

  // Color Palette for Real Paper Drawing
  final List<Color> _brushColors = [
    const Color(0xFF1E293B), // Pencil Charcoal
    const Color(0xFF2563EB), // Ink Blue
    const Color(0xFFDC2626), // Crayon Red
    const Color(0xFF16A34A), // Forest Green
    const Color(0xFFD97706), // Warm Amber
    const Color(0xFF9333EA), // Royal Violet
  ];
  late Color _selectedColor;

  // Audio & Animation states
  bool _isSpeaking = false;
  bool _showCelebration = false;
  late AnimationController _celebrationController;
  late AnimationController _confettiController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialLetterIndex.clamp(0, _activeItems.length - 1);
    _selectedColor = _brushColors[1]; // Ink Blue default

    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    // Phonics pronunciation is triggered strictly when the child taps the speaker button
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    _confettiController.dispose();
    _speechService.stopTts();
    super.dispose();
  }

  Future<void> _speakCurrentLetter() async {
    if (!mounted || _isSpeaking) return;
    final item = _activeItems[_currentIndex];
    final lvl = widget.level?.levelNumber ?? 1;
    setState(() => _isSpeaking = true);

    try {
      if (_isWordMode) {
        // In Word Mode: Speak the target word calmly, pause, then repeat word!
        await _speechService.speak(item.word, slow: true);
        await Future.delayed(const Duration(milliseconds: 600));
        if (mounted) {
          await _speechService.speak(item.word, slow: false);
        }
      } else {
        if (lvl == 1) {
          // Level 1: Letter name strictly once -> pause -> example word -> pause -> repeat word!
          await _speechService.speak(item.upper, slow: false);
          await Future.delayed(const Duration(milliseconds: 650));
          if (mounted) {
            await _speechService.speak(item.word, slow: true);
            await Future.delayed(const Duration(milliseconds: 500));
            if (mounted) {
              await _speechService.speak(item.word, slow: false);
            }
          }
        } else {
          // Levels 2-5: Phonics chunk / sound combination -> pause -> target word -> pause -> repeat word!
          await _speechService.speak(item.letter, slow: true);
          await Future.delayed(const Duration(milliseconds: 650));
          if (mounted) {
            await _speechService.speak(item.word, slow: true);
            await Future.delayed(const Duration(milliseconds: 500));
            if (mounted) {
              await _speechService.speak(item.word, slow: false);
            }
          }
        }
      }
    } catch (_) {}

    if (mounted) setState(() => _isSpeaking = false);
  }

  void _clearCanvas() {
    setState(() {
      _strokes.clear();
      _currentStroke.clear();
    });
  }

  void _onStrokeFinished() {
    if (_currentStroke.isNotEmpty) {
      setState(() {
        _strokes.add(DrawnStroke(
          points: List.from(_currentStroke),
          color: _selectedColor,
          strokeWidth: _currentStrokeWidth,
        ));
        _currentStroke.clear();
      });
    }
  }

  void _submitAttempt() {
    setState(() {
      _attemptCount++;
    });

    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}

    // Celebration burst & Auto-Advance to next letter / level
    _triggerCelebration();
  }

  void _triggerCelebration() {
    setState(() => _showCelebration = true);
    _celebrationController.forward(from: 0.0);
    _confettiController.forward(from: 0.0);

    // Spoken encouragement
    final item = _activeItems[_currentIndex];
    _speechService.speak('Great job! ${item.word}!', slow: false);

    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) {
        setState(() => _showCelebration = false);
        _saveWritingProgress();
        if (_currentIndex < _activeItems.length - 1) {
          _nextLetter();
        } else {
          _showAllLettersCompletedDialog();
        }
      }
    });
  }

  void _showAllLettersCompletedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFF10B981), width: 2),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.stars_rounded, size: 28, color: Color(0xFFFFBA20)),
            const SizedBox(width: 8),
            Text(
              'Awesome Work, Champion! 🎓',
              style: GoogleFonts.cairo(
                color: const Color(0xFF1E293B),
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
          ],
        ),
        content: Text(
          'Congratulations! You mastered tracing these words and earned gold stars!',
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(
            color: const Color(0xFF475569),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop(true);
              },
              child: Text(
                'Back to Island 🌟',
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveWritingProgress() async {
    final session = ref.read(sessionProvider);
    final user = session.user;
    final level = widget.level;
    if (user != null && level != null) {
      final progressRepo = ref.read(progressRepositoryProvider);
      final result = await progressRepo.completeSkillAndCheckLevelUnlock(
        userId: user.id,
        levelId: level.id,
        track: 'kids',
        levelNumber: level.levelNumber,
        skill: 'writing',
        score: 100,
        starsEarned: 15,
      );
      ref.read(sessionProvider.notifier).updateUser(result.updatedUser);
    }
  }

  void _nextLetter() {
    if (_currentIndex < _activeItems.length - 1) {
      try {
        HapticFeedback.selectionClick();
      } catch (_) {}
      setState(() {
        _currentIndex++;
        _attemptCount = 0;
        _clearCanvas();
      });
      _speakCurrentLetter();
    }
  }

  void _prevLetter() {
    if (_currentIndex > 0) {
      try {
        HapticFeedback.selectionClick();
      } catch (_) {}
      setState(() {
        _currentIndex--;
        _attemptCount = 0;
        _clearCanvas();
      });
      _speakCurrentLetter();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentItem = _activeItems[_currentIndex];
    final targetDisplay = _isWordMode
        ? currentItem.shortWord
        : (widget.level?.levelNumber == 1 ? '${currentItem.upper} ${currentItem.lower}' : currentItem.upper);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FD),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE9F3FE),
              Color(0xFFF7FAFD),
              Color(0xFFFFFFFF),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 1. Top HUD
              _buildTopBar(),

              // 2. Letter Carousel Bar (A–Z Pills)
              _buildLetterCarousel(),

              // 3. Word & Phonics Info Card
              _buildPhonicsCard(currentItem),

              // 4. Interactive Sketchpad Canvas (Real Notebook Paper Page)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Stack(
                    children: [
                      // Paper Container with Shadow & Page-Turn Transition
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 320),
                        transitionBuilder: (child, animation) {
                          return SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.06, 0.0),
                              end: Offset.zero,
                            ).animate(CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutCubic,
                            )),
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          );
                        },
                        child: Container(
                          key: ValueKey('notebook_paper_${_currentIndex}_$_isWordMode'),
                          width: double.infinity,
                          height: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEFDF7), // Authentic Notebook Paper Cream
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                            border: Border.all(
                              color: const Color(0xFFE2E8F0),
                              width: 1.5,
                            ),
                          ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Stack(
                            children: [
                              // A. Real Notebook Paper Background & Huge Tracing Letter
                              CustomPaint(
                                size: Size.infinite,
                                painter: _RealNotebookPaperPainter(
                                  targetText: targetDisplay,
                                  isWordMode: _isWordMode,
                                ),
                              ),

                              // B. User Gesture Drawing Layer
                              GestureDetector(
                                onPanStart: (details) {
                                  final renderBox = context.findRenderObject() as RenderBox?;
                                  if (renderBox != null) {
                                    setState(() {
                                      _currentPointerPos = details.localPosition;
                                      _currentStroke = [details.localPosition];
                                    });
                                  }
                                },
                                onPanUpdate: (details) {
                                  setState(() {
                                    _currentPointerPos = details.localPosition;
                                    _currentStroke.add(details.localPosition);
                                  });
                                },
                                onPanEnd: (_) {
                                  _onStrokeFinished();
                                  setState(() {
                                    _currentPointerPos = null;
                                  });
                                },
                                onPanCancel: () {
                                  setState(() {
                                    _currentPointerPos = null;
                                  });
                                },
                                child: CustomPaint(
                                  size: Size.infinite,
                                  painter: _FreehandDrawingPainter(
                                    strokes: _strokes,
                                    currentStroke: _currentStroke,
                                    activeColor: _selectedColor,
                                    activeStrokeWidth: _currentStrokeWidth,
                                  ),
                                ),
                              ),

                              // B2. 3D Floating Pencil / Brush Pointer over drawing point
                              if (_currentPointerPos != null)
                                Positioned(
                                  left: _currentPointerPos!.dx - 8,
                                  top: _currentPointerPos!.dy - 46,
                                  child: IgnorePointer(
                                    child: _build3DToolPointer(),
                                  ),
                                ),

                              // C. Repetition Stars Badge on Paper
                              Positioned(
                                top: 12,
                                left: 60,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.06),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                    border: Border.all(
                                      color: const Color(0xFFFFD54F),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      ...List.generate(_targetAttempts, (idx) {
                                        final isAchieved = idx < _attemptCount;
                                        return Icon(
                                          isAchieved
                                              ? Icons.star_rounded
                                              : Icons.star_outline_rounded,
                                          size: 18,
                                          color: isAchieved
                                              ? const Color(0xFFFF9500)
                                              : const Color(0xFFCBD5E1),
                                        );
                                      }),
                                      const SizedBox(width: 6),
                                      Text(
                                        '$_attemptCount/$_targetAttempts',
                                        style: GoogleFonts.fredoka(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFFE65100),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // D. Mode Switcher (Letter vs Word)
                              Positioned(
                                top: 12,
                                right: 14,
                                child: GestureDetector(
                                  onTap: () {
                                    try {
                                      HapticFeedback.selectionClick();
                                    } catch (_) {}
                                    setState(() {
                                      _isWordMode = !_isWordMode;
                                      _clearCanvas();
                                    });
                                    _speakCurrentLetter();
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.06),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                      border: Border.all(
                                        color: const Color(0xFF93C5FD),
                                        width: 1.2,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          _isWordMode
                                              ? Icons.spellcheck_rounded
                                              : Icons.text_fields_rounded,
                                          size: 15,
                                          color: const Color(0xFF0284C7),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          _isWordMode ? 'Word Mode' : 'Letter Mode',
                                          style: GoogleFonts.fredoka(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF0284C7),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              // E. Confetti Particle Falling Overlay
                              if (_showCelebration)
                                Positioned.fill(
                                  child: AnimatedBuilder(
                                    animation: _confettiController,
                                    builder: (context, _) {
                                      return CustomPaint(
                                        painter: _ConfettiCelebrationPainter(
                                          progress: _confettiController.value,
                                        ),
                                      );
                                    },
                                  ),
                                ),

                              // F. Celebration Animation Overlay Badge
                              if (_showCelebration)
                                Center(
                                  child: AnimatedBuilder(
                                    animation: _celebrationController,
                                    builder: (context, _) {
                                      final scale = 1.0 +
                                          sin(_celebrationController.value * pi) * 0.25;
                                      return Transform.scale(
                                        scale: scale,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 24, vertical: 14),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(24),
                                            border: Border.all(
                                              color: const Color(0xFFFF9500),
                                              width: 2.5,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFFFF9500).withOpacity(0.35),
                                                blurRadius: 25,
                                                spreadRadius: 2,
                                              ),
                                            ],
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.star_rounded,
                                                  size: 34, color: Color(0xFFFF9500)),
                                              const SizedBox(width: 8),
                                              Text(
                                                'SUPER TRACE! ⭐',
                                                style: GoogleFonts.fredoka(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w700,
                                                  color: const Color(0xFFE65100),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      ),
                    ],
                  ),
                ),
              ),

              // 5. Bottom Toolbar: Color Palette, Eraser, Submit
              _buildBottomControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Clay Back Button
          InkWell(
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 16,
                color: Color(0xFF1E293B),
              ),
            ),
          ),

          // Title
          Row(
            children: [
              const Icon(Icons.edit_note_rounded, size: 22, color: Color(0xFFE65100)),
              const SizedBox(width: 6),
              Text(
                'NOTEBOOK TRACING ✏️',
                style: GoogleFonts.fredoka(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),

          // Sound Speaker Button
          TactilePress(
            onTap: _speakCurrentLetter,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isSpeaking ? const Color(0xFFFF9500) : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
                border: Border.all(
                  color: const Color(0xFFFFB800),
                  width: 1.5,
                ),
              ),
              child: Icon(
                _isSpeaking ? Icons.volume_up_rounded : Icons.volume_down_rounded,
                size: 20,
                color: _isSpeaking ? Colors.white : const Color(0xFFE65100),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLetterCarousel() {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: _activeItems.length,
        itemBuilder: (context, index) {
          final isSelected = index == _currentIndex;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: GestureDetector(
              onTap: () {
                try {
                  HapticFeedback.selectionClick();
                } catch (_) {}
                setState(() {
                  _currentIndex = index;
                  _attemptCount = 0;
                  _clearCanvas();
                });
                _speakCurrentLetter();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFFF9500) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: isSelected
                          ? const Color(0xFFFF9500).withOpacity(0.3)
                          : Colors.black.withOpacity(0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFFFF9500)
                        : const Color(0xFFE2E8F0),
                    width: isSelected ? 1.5 : 1.0,
                  ),
                ),
                child: Center(
                  child: Text(
                    _activeItems[index].letter,
                    style: GoogleFonts.fredoka(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPhonicsCard(PhonicsLetterInfo item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Text(
                  item.sound,
                  style: GoogleFonts.fredoka(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFB45309),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.word,
                    style: GoogleFonts.fredoka(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  Text(
                    'Sound: /${item.sound}/',
                    style: GoogleFonts.fredoka(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF059669),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Short Word Preview Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFBAE6FD)),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_stories_rounded, size: 14, color: Color(0xFF0284C7)),
                const SizedBox(width: 4),
                Text(
                  'Word: ${item.shortWord}',
                  style: GoogleFonts.fredoka(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0284C7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              // Previous Letter
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(width: 36, height: 36),
                onPressed: _currentIndex > 0 ? _prevLetter : null,
                icon: const Icon(Icons.arrow_back_rounded),
                color: _currentIndex > 0 ? const Color(0xFF1E293B) : const Color(0xFFCBD5E1),
                iconSize: 22,
              ),

              const SizedBox(width: 4),

              // Pen vs Brush Switcher (Smart Tool Toggle)
              TactilePress(
                onTap: () {
                  try {
                    HapticFeedback.selectionClick();
                  } catch (_) {}
                  setState(() => _isBrushMode = !_isBrushMode);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: _isBrushMode ? const Color(0xFFFEF3C7) : const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _isBrushMode ? const Color(0xFFF59E0B) : const Color(0xFF3B82F6),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isBrushMode ? Icons.brush_rounded : Icons.edit_rounded,
                        size: 14,
                        color: _isBrushMode ? const Color(0xFFD97706) : const Color(0xFF2563EB),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _isBrushMode ? 'Brush' : 'Pencil',
                        style: GoogleFonts.cairo(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: _isBrushMode ? const Color(0xFFD97706) : const Color(0xFF2563EB),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 4),

              // Color Palette Swatches (Horizontally Scrollable)
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: _brushColors.map((c) {
                      final isChosen = _selectedColor == c;
                      return GestureDetector(
                        onTap: () {
                          try {
                            HapticFeedback.selectionClick();
                          } catch (_) {}
                          setState(() => _selectedColor = c);
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: isChosen ? 30 : 22,
                          height: isChosen ? 30 : 22,
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isChosen ? const Color(0xFF1E293B) : Colors.black12,
                              width: isChosen ? 2.5 : 1.0,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(width: 6),

              // Clear Button
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(width: 36, height: 36),
                onPressed: _clearCanvas,
                icon: const Icon(Icons.refresh_rounded),
                color: const Color(0xFF64748B),
                tooltip: 'Clear & Retry',
                iconSize: 22,
              ),

              const SizedBox(width: 4),

              // Submit / Done Button
              TactilePress(
                onTap: _submitAttempt,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF10B981), Color(0xFF059669)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF10B981).withOpacity(0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_rounded, size: 15, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        'DONE ➡️',
                        style: GoogleFonts.fredoka(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 4),

              // Next Letter
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(width: 36, height: 36),
                onPressed: _currentIndex < _activeItems.length - 1 ? _nextLetter : null,
                icon: const Icon(Icons.arrow_forward_rounded),
                color: _currentIndex < _activeItems.length - 1 ? const Color(0xFF1E293B) : const Color(0xFFCBD5E1),
                iconSize: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _build3DToolPointer() {
    return Transform.rotate(
      angle: -0.42,
      alignment: Alignment.bottomLeft,
      child: Container(
        width: 16,
        height: 62,
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(8),
            bottom: Radius.circular(3),
          ),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: _isBrushMode
                ? [
                    const Color(0xFFD4A373),
                    const Color(0xFFFAEDCD),
                    const Color(0xFFCCD5AE),
                  ]
                : [
                    const Color(0xFFFFB703),
                    const Color(0xFFFFD166),
                    const Color(0xFFFB8500),
                  ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.32),
              blurRadius: 8,
              offset: const Offset(4, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              height: 10,
              decoration: BoxDecoration(
                color: _isBrushMode ? const Color(0xFF64748B) : const Color(0xFFFF4D6D),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
              ),
            ),
            const Spacer(),
            Container(height: 3, color: const Color(0xFFFFD700)),
            Container(
              height: 12,
              decoration: BoxDecoration(
                color: _selectedColor,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(3)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for an authentic ruled student spiral notebook page with perfectly scaled guide letters/words
class _RealNotebookPaperPainter extends CustomPainter {
  final String targetText;
  final bool isWordMode;

  _RealNotebookPaperPainter({
    required this.targetText,
    required this.isWordMode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const marginX = 40.0;

    // 1. Draw Subtle Ruled Notebook Lines across the page every 30px
    final faintRulePaint = Paint()
      ..color = const Color(0xFFE2E8F0).withOpacity(0.65)
      ..strokeWidth = 1.0;
    double currentRuleY = 24.0;
    while (currentRuleY < size.height) {
      canvas.drawLine(
        Offset(marginX, currentRuleY),
        Offset(size.width - 12, currentRuleY),
        faintRulePaint,
      );
      currentRuleY += 30.0;
    }

    // 2. Draw Left Vertical Red Margin Line
    final marginPaint = Paint()
      ..color = const Color(0xFFEF4444).withOpacity(0.55)
      ..strokeWidth = 2.0;
    canvas.drawLine(const Offset(marginX, 0), Offset(marginX, size.height), marginPaint);

    // 3. Draw Spiral Binding Rings along the left edge
    final ringHolePaint = Paint()
      ..color = const Color(0xFF334155).withOpacity(0.25)
      ..style = PaintingStyle.fill;
    final ringWirePaint = Paint()
      ..color = const Color(0xFF94A3B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final ringHighlightPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final numRings = 7;
    for (int i = 0; i < numRings; i++) {
      final y = size.height * (0.08 + i * (0.84 / (numRings - 1)));
      // Punch hole
      canvas.drawCircle(Offset(14, y), 5.5, ringHolePaint);
      // Metallic wire coil
      final wirePath = Path()
        ..moveTo(0, y - 4)
        ..quadraticBezierTo(24, y - 6, 14, y)
        ..quadraticBezierTo(2, y + 6, 0, y + 4);
      canvas.drawPath(wirePath, ringWirePaint);
      canvas.drawPath(wirePath, ringHighlightPaint);
    }

    // 4. Draw Central Primary Handwriting Guidelines (Top Sky Blue, Midline Dashed, Baseline Red)
    final topY = size.height * 0.22;
    final midY = size.height * 0.50;
    final baseY = size.height * 0.78;

    final blueLinePaint = Paint()
      ..color = const Color(0xFF60A5FA).withOpacity(0.85)
      ..strokeWidth = 2.0;

    final redLinePaint = Paint()
      ..color = const Color(0xFFEF4444).withOpacity(0.8)
      ..strokeWidth = 2.2;

    final dashPaint = Paint()
      ..color = const Color(0xFF64748B).withOpacity(0.85)
      ..strokeWidth = 1.8;

    // Top Line (Sky Blue)
    canvas.drawLine(Offset(marginX, topY), Offset(size.width - 12, topY), blueLinePaint);

    // Base Line (Primary Red)
    canvas.drawLine(Offset(marginX, baseY), Offset(size.width - 12, baseY), redLinePaint);

    // Dashed Midline
    const dashWidth = 8.0;
    const dashSpace = 6.0;
    double startX = marginX + 4;
    while (startX < size.width - 12) {
      canvas.drawLine(Offset(startX, midY), Offset(startX + dashWidth, midY), dashPaint);
      startX += dashWidth + dashSpace;
    }

    // 5. Dynamic text sizing with zero clipping across word lengths
    final availableWidth = (size.width - marginX - 16).clamp(60.0, 600.0);
    final textLen = targetText.length;
    double fontSize;
    double letterSpacing;

    if (textLen <= 1) {
      fontSize = 145.0;
      letterSpacing = 2.0;
    } else if (textLen == 2) {
      fontSize = 105.0;
      letterSpacing = 4.0;
    } else if (textLen == 3) {
      fontSize = 66.0;
      letterSpacing = 4.0;
    } else if (textLen <= 5) {
      fontSize = 44.0;
      letterSpacing = 3.0;
    } else if (textLen <= 7) {
      fontSize = 32.0;
      letterSpacing = 2.0;
    } else {
      fontSize = 24.0;
      letterSpacing = 1.5;
    }

    TextPainter buildPainter(double fs, double ls) {
      return TextPainter(
        text: TextSpan(
          text: targetText,
          style: TextStyle(
            fontSize: fs,
            fontWeight: FontWeight.w900,
            fontFamily: 'Fredoka',
            letterSpacing: ls,
            color: const Color(0xFF334155).withOpacity(0.18),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    }

    var textPainter = buildPainter(fontSize, letterSpacing);
    if (textPainter.width > availableWidth) {
      final scale = (availableWidth / textPainter.width) * 0.92;
      fontSize *= scale;
      letterSpacing *= scale;
      textPainter = buildPainter(fontSize, letterSpacing);
    }

    final textOffset = Offset(
      marginX + 8 + (size.width - marginX - 8 - textPainter.width) / 2,
      (size.height - textPainter.height) / 2,
    );

    textPainter.paint(canvas, textOffset);
  }

  @override
  bool shouldRepaint(covariant _RealNotebookPaperPainter oldDelegate) {
    return oldDelegate.targetText != targetText || oldDelegate.isWordMode != isWordMode;
  }
}

/// Model for a distinct stroke preserving individual tool properties
class DrawnStroke {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;

  const DrawnStroke({
    required this.points,
    required this.color,
    required this.strokeWidth,
  });
}

/// Custom painter for individual freehand strokes drawn by the child
class _FreehandDrawingPainter extends CustomPainter {
  final List<DrawnStroke> strokes;
  final List<Offset> currentStroke;
  final Color activeColor;
  final double activeStrokeWidth;

  _FreehandDrawingPainter({
    required this.strokes,
    required this.currentStroke,
    required this.activeColor,
    required this.activeStrokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw completed strokes with their individual colors & widths
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final paint = Paint()
        ..color = stroke.color
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = stroke.strokeWidth
        ..style = PaintingStyle.stroke;

      if (stroke.points.length == 1) {
        canvas.drawCircle(stroke.points.first, stroke.strokeWidth / 2, paint..style = PaintingStyle.fill);
      } else {
        final path = Path();
        path.moveTo(stroke.points.first.dx, stroke.points.first.dy);
        for (int i = 1; i < stroke.points.length; i++) {
          path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
        }
        canvas.drawPath(path, paint);
      }
    }

    // 2. Draw current active stroke being drawn right now
    if (currentStroke.isNotEmpty) {
      final activePaint = Paint()
        ..color = activeColor
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = activeStrokeWidth
        ..style = PaintingStyle.stroke;

      if (currentStroke.length == 1) {
        canvas.drawCircle(currentStroke.first, activeStrokeWidth / 2, activePaint..style = PaintingStyle.fill);
      } else {
        final path = Path();
        path.moveTo(currentStroke.first.dx, currentStroke.first.dy);
        for (int i = 1; i < currentStroke.length; i++) {
          path.lineTo(currentStroke[i].dx, currentStroke[i].dy);
        }
        canvas.drawPath(path, activePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FreehandDrawingPainter oldDelegate) => true;
}

/// Cheerful falling confetti particles painter for success celebration
class _ConfettiCelebrationPainter extends CustomPainter {
  final double progress;

  _ConfettiCelebrationPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(42);
    final paint = Paint()..style = PaintingStyle.fill;

    final colors = [
      const Color(0xFFFF9500),
      const Color(0xFF10B981),
      const Color(0xFF3B82F6),
      const Color(0xFFEC4899),
      const Color(0xFF8B5CF6),
      const Color(0xFFFBBF24),
    ];

    for (int i = 0; i < 35; i++) {
      final color = colors[i % colors.length];
      final startX = random.nextDouble() * size.width;
      final speed = 0.6 + random.nextDouble() * 0.7;
      final y = ((progress * speed * size.height * 1.2) + (random.nextDouble() * 50)) % (size.height + 40);
      final x = startX + sin((progress * 4 * pi) + i) * 20;
      final rot = progress * 6 * pi + i;

      paint.color = color.withOpacity((1.0 - progress * 0.4).clamp(0.0, 1.0));

      canvas.save();
      canvas.translate(x, y - 20);
      canvas.rotate(rot);
      if (i % 2 == 0) {
        canvas.drawRect(const Rect.fromLTWH(-5, -3, 10, 6), paint);
      } else {
        canvas.drawCircle(Offset.zero, 4.0, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiCelebrationPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
