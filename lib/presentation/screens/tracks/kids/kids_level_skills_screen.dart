import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/offline_speech_service.dart';
import '../../../../core/widgets/tactile_press.dart';
import '../../../../data/models/level_model.dart';
import '../../../../data/models/user_progress_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/sponge_staggered_entrance.dart';
import '../../../widgets/kids_level_milestone_celebration_dialog.dart';
import '../../../widgets/living_kids_background.dart';
import '../../../widgets/leo_mascot_guide.dart';
import 'kids_exercise_screen.dart';
import 'kids_games_hub_screen.dart';
import 'kids_matching_game_screen.dart';
import 'kids_phonics_video_screen.dart';
import 'letter_tracing_sketch_screen.dart';

class KidsLevelSkillsScreen extends ConsumerStatefulWidget {
  final LevelModel level;

  const KidsLevelSkillsScreen({
    super.key,
    required this.level,
  });

  @override
  ConsumerState<KidsLevelSkillsScreen> createState() => _KidsLevelSkillsScreenState();
}

class _KidsLevelSkillsScreenState extends ConsumerState<KidsLevelSkillsScreen> {
  List<UserProgressModel> _progressList = [];
  bool _isLoading = true;
  bool _showLeoGuide = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final session = ref.read(sessionProvider);
    final user = session.user;
    if (user != null) {
      final progressRepo = ref.read(progressRepositoryProvider);
      final list = await progressRepo.getLevelProgress(user.id, widget.level.id);
      if (mounted) {
        setState(() {
          _progressList = list;
          _isLoading = false;
        });
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  bool _isSkillCompleted(String skill) {
    return _progressList.any((p) =>
        p.skill.toLowerCase() == skill.toLowerCase() && p.completed);
  }

  void _openExercise(String skill) async {
    try {
      HapticFeedback.selectionClick();
    } catch (_) {}

    if (skill.toLowerCase() == 'writing') {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => LetterTracingSketchScreen(level: widget.level),
        ),
      );
      _loadProgress();
      return;
    }

    final completed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => KidsExerciseScreen(
          level: widget.level,
          skill: skill,
        ),
      ),
    );

    if (completed == true) {
      _loadProgress();
    }
  }

  void _showMasteryChecklistModal() {
    final speechService = OfflineSpeechService();
    final int levelNum = widget.level.levelNumber;
    final String sheetTitle;
    final List<Map<String, String>> items;

    if (levelNum == 2) {
      sheetTitle = 'Short Vowels (CVC) Mastery List';
      items = const [
        // Unit 1: Short a (-am, -an)
        {'letter': '-am', 'word': 'Ram'},
        {'letter': '-am', 'word': 'Jam'},
        {'letter': '-an', 'word': 'Fan'},
        {'letter': '-an', 'word': 'Pan'},
        {'letter': '-an', 'word': 'Can'},
        {'letter': 'Short a', 'word': 'Cat'},
        // Unit 2: Short a (-ag, -ap, -at, -ad)
        {'letter': '-ag', 'word': 'Bag'},
        {'letter': '-ap', 'word': 'Cap'},
        {'letter': '-ap', 'word': 'Map'},
        {'letter': '-at', 'word': 'Bat'},
        {'letter': '-at', 'word': 'Rat'},
        {'letter': '-at', 'word': 'Hat'},
        // Unit 3: Short e (-eb, -et, -en, -ed)
        {'letter': '-eb', 'word': 'Web'},
        {'letter': 'Short e', 'word': 'Egg'},
        {'letter': '-et', 'word': 'Jet'},
        {'letter': '-et', 'word': 'Net'},
        {'letter': '-en', 'word': 'Hen'},
        {'letter': '-ed', 'word': 'Bed'},
        // Unit 4: Short i (-ib, -ip, -id)
        {'letter': '-ib', 'word': 'Bib'},
        {'letter': '-ip', 'word': 'Zip'},
        {'letter': '-id', 'word': 'Kid'},
        {'letter': '-id', 'word': 'Lid'},
        {'letter': 'Short i', 'word': 'Pig'},
        {'letter': '-ib', 'word': 'Nib'},
        // Unit 5: Short i (-in, -ig, -ix, -it)
        {'letter': '-in', 'word': 'Pin'},
        {'letter': '-in', 'word': 'Fin'},
        {'letter': '-ig', 'word': 'Fig'},
        {'letter': '-ig', 'word': 'Wig'},
        {'letter': '-in', 'word': 'Bin'},
        {'letter': '-ix', 'word': 'Six'},
        // Unit 6: Short o (-ot, -op, -og)
        {'letter': 'Short o', 'word': 'Octopus'},
        {'letter': '-ot', 'word': 'Pot'},
        {'letter': '-op', 'word': 'Top'},
        {'letter': '-op', 'word': 'Mop'},
        {'letter': '-op', 'word': 'Hop'},
        {'letter': '-op', 'word': 'Pop'},
        // Unit 7: Short u (-ug, -up, -ud)
        {'letter': '-ug', 'word': 'Bug'},
        {'letter': '-ug', 'word': 'Rug'},
        {'letter': '-ug', 'word': 'Mug'},
        {'letter': '-ug', 'word': 'Jug'},
        {'letter': '-up', 'word': 'Cup'},
        {'letter': '-up', 'word': 'Pup'},
        // Unit 8: Short u (-ut, -ub, -un)
        {'letter': '-ut', 'word': 'Nut'},
        {'letter': '-ut', 'word': 'Hut'},
        {'letter': '-ub', 'word': 'Tub'},
        {'letter': '-ub', 'word': 'Cub'},
        {'letter': '-ub', 'word': 'Sub'},
        {'letter': '-un', 'word': 'Bun'},
      ];
    } else if (levelNum == 3) {
      sheetTitle = 'Long Vowels & Vowel Teams Mastery List';
      items = const [
        // Unit 1: Long a (a_e)
        {'letter': 'a_e', 'word': 'Cake'},
        {'letter': 'a_e', 'word': 'Lake'},
        {'letter': 'a_e', 'word': 'Game'},
        {'letter': 'a_e', 'word': 'Gate'},
        {'letter': 'a_e', 'word': 'Wave'},
        {'letter': 'a_e', 'word': 'Tape'},
        // Unit 2: Long i (i_e)
        {'letter': 'i_e', 'word': 'Bike'},
        {'letter': 'i_e', 'word': 'Kite'},
        {'letter': 'i_e', 'word': 'Pine'},
        {'letter': 'i_e', 'word': 'Five'},
        {'letter': 'i_e', 'word': 'Lime'},
        {'letter': 'i_e', 'word': 'Hive'},
        // Unit 3: Long o & u (o_e, u_e)
        {'letter': 'o_e', 'word': 'Bone'},
        {'letter': 'o_e', 'word': 'Rose'},
        {'letter': 'o_e', 'word': 'Rope'},
        {'letter': 'u_e', 'word': 'Cube'},
        {'letter': 'u_e', 'word': 'Tube'},
        {'letter': 'u_e', 'word': 'Mule'},
        // Unit 4: Long a (ai, ay)
        {'letter': 'ai', 'word': 'Rain'},
        {'letter': 'ai', 'word': 'Train'},
        {'letter': 'ai', 'word': 'Snail'},
        {'letter': 'ai', 'word': 'Mail'},
        {'letter': 'ay', 'word': 'Hay'},
        {'letter': 'ay', 'word': 'Tray'},
        // Unit 5: Long e (ee, ea, ey, y)
        {'letter': 'ee', 'word': 'Bee'},
        {'letter': 'ee', 'word': 'Tree'},
        {'letter': 'ea', 'word': 'Leaf'},
        {'letter': 'ea', 'word': 'Peach'},
        {'letter': 'ey', 'word': 'Key'},
        {'letter': 'ey', 'word': 'Monkey'},
        // Unit 6: Long i (igh, ie, y)
        {'letter': 'igh', 'word': 'Light'},
        {'letter': 'igh', 'word': 'Night'},
        {'letter': 'ie', 'word': 'Pie'},
        {'letter': 'ie', 'word': 'Tie'},
        {'letter': '-y', 'word': 'Fly'},
        {'letter': '-y', 'word': 'Sky'},
        // Unit 7: Long o (oa, ow)
        {'letter': 'oa', 'word': 'Boat'},
        {'letter': 'oa', 'word': 'Coat'},
        {'letter': 'oa', 'word': 'Goat'},
        {'letter': 'oa', 'word': 'Soap'},
        {'letter': 'ow', 'word': 'Bow'},
        {'letter': 'ow', 'word': 'Snow'},
        // Unit 8: Long u (ue, ui, oo)
        {'letter': 'ue', 'word': 'Blue'},
        {'letter': 'ue', 'word': 'Glue'},
        {'letter': 'ui', 'word': 'Fruit'},
        {'letter': 'ui', 'word': 'Juice'},
        {'letter': 'oo', 'word': 'Moon'},
        {'letter': 'oo', 'word': 'Spoon'},
      ];
    } else if (levelNum == 4) {
      sheetTitle = 'Blends & Digraphs Mastery List (Level 4)';
      items = const [
        // Unit 1: L-Blends
        {'letter': 'bl-', 'word': 'Blanket'},
        {'letter': 'cl-', 'word': 'Clock'},
        {'letter': 'fl-', 'word': 'Flag'},
        {'letter': 'gl-', 'word': 'Glass'},
        {'letter': 'pl-', 'word': 'Plane'},
        {'letter': 'sl-', 'word': 'Slide'},
        // Unit 2: R-Blends
        {'letter': 'br-', 'word': 'Bread'},
        {'letter': 'cr-', 'word': 'Crab'},
        {'letter': 'dr-', 'word': 'Drum'},
        {'letter': 'fr-', 'word': 'Frog'},
        {'letter': 'gr-', 'word': 'Grapes'},
        {'letter': 'tr-', 'word': 'Truck'},
        // Unit 3: S-Blends
        {'letter': 'sn-', 'word': 'Snail'},
        {'letter': 'sp-', 'word': 'Spoon'},
        {'letter': 'st-', 'word': 'Star'},
        {'letter': 'sw-', 'word': 'Swan'},
        {'letter': 'sw-', 'word': 'Sweater'},
        {'letter': 'sp-', 'word': 'Spider'},
        // Unit 4: Digraphs
        {'letter': 'ch-', 'word': 'Chair'},
        {'letter': 'ch-', 'word': 'Chick'},
        {'letter': '-tch', 'word': 'Watch'},
        {'letter': 'sh-', 'word': 'Sheep'},
        {'letter': 'sh-', 'word': 'Ship'},
        {'letter': 'sh-', 'word': 'Shell'},
        // Unit 5: Digraphs
        {'letter': 'th-', 'word': 'Three'},
        {'letter': 'wh-', 'word': 'Whale'},
        {'letter': 'wh-', 'word': 'Wheel'},
        {'letter': 'wh-', 'word': 'Whistle'},
        {'letter': 'ph-', 'word': 'Phone'},
        {'letter': '-ph-', 'word': 'Dolphin'},
        // Unit 6: Silent & Special Pairs
        {'letter': 'kn-', 'word': 'Knight'},
        {'letter': 'wr-', 'word': 'Wreath'},
        {'letter': '-mb', 'word': 'Lamb'},
        {'letter': '-ck', 'word': 'Duck'},
        {'letter': 'qu-', 'word': 'Queen'},
        {'letter': 'qu-', 'word': 'Quilt'},
        // Unit 7: Ending Teams
        {'letter': '-nt', 'word': 'Tent'},
        {'letter': '-nk', 'word': 'Bank'},
        {'letter': '-ng', 'word': 'Ring'},
        {'letter': '-ng', 'word': 'Swing'},
        {'letter': '-nd', 'word': 'Pond'},
        {'letter': '-ll', 'word': 'Bell'},
        // Unit 8: Final Blends & Soft c/g
        {'letter': '-lt', 'word': 'Belt'},
        {'letter': '-mp', 'word': 'Lamp'},
        {'letter': '-sk', 'word': 'Desk'},
        {'letter': '-st', 'word': 'Nest'},
        {'letter': 'Soft c', 'word': 'Circus'},
        {'letter': 'Soft g', 'word': 'Giraffe'},
      ];
    } else if (levelNum == 5) {
      sheetTitle = 'Advanced Phonics Mastery List (Level 5)';
      items = const [
        // Unit 1: R-Controlled (ar, or)
        {'letter': 'ar', 'word': 'Car'},
        {'letter': 'ar', 'word': 'Star'},
        {'letter': 'ar', 'word': 'Park'},
        {'letter': 'ar', 'word': 'Farm'},
        {'letter': 'or', 'word': 'Horse'},
        {'letter': 'or', 'word': 'Corn'},
        // Unit 2: R-Controlled (er, ir, ur)
        {'letter': 'ir', 'word': 'Bird'},
        {'letter': 'ir', 'word': 'Girl'},
        {'letter': 'ur', 'word': 'Turtle'},
        {'letter': 'ur', 'word': 'Nurse'},
        {'letter': 'ur', 'word': 'Purse'},
        // Unit 3: Diphthongs (oi, oy)
        {'letter': 'oi', 'word': 'Coin'},
        {'letter': 'oi', 'word': 'Point'},
        {'letter': 'oi', 'word': 'Boil'},
        {'letter': 'oy', 'word': 'Boy'},
        {'letter': 'oy', 'word': 'Toy'},
        {'letter': 'oy', 'word': 'Royal'},
        // Unit 4: Diphthongs (ou, ow)
        {'letter': 'ou', 'word': 'House'},
        {'letter': 'ou', 'word': 'Mouse'},
        {'letter': 'ou', 'word': 'Cloud'},
        {'letter': 'ow', 'word': 'Cow'},
        {'letter': 'ow', 'word': 'Owl'},
        {'letter': 'ow', 'word': 'Town'},
        // Unit 5: Variant Vowels (oo, au, aw)
        {'letter': 'oo', 'word': 'Book'},
        {'letter': 'oo', 'word': 'Moon'},
        {'letter': 'oo', 'word': 'Spoon'},
        {'letter': 'aw', 'word': 'Saw'},
        {'letter': 'aw', 'word': 'Claw'},
        {'letter': 'aw', 'word': 'Straw'},
        // Unit 6: Soft c & Soft g
        {'letter': 'ci', 'word': 'City'},
        {'letter': 'ci', 'word': 'Pencil'},
        {'letter': 'gi', 'word': 'Giraffe'},
        {'letter': 'ge', 'word': 'Gem'},
        {'letter': 'dge', 'word': 'Bridge'},
        {'letter': 'dge', 'word': 'Badge'},
        // Unit 7: Silent & Tricky Letters
        {'letter': 'kn', 'word': 'Knight'},
        {'letter': 'wr', 'word': 'Wrap'},
        {'letter': 'mb', 'word': 'Lamb'},
        {'letter': 'mb', 'word': 'Comb'},
        {'letter': 'gh', 'word': 'Ghost'},
        {'letter': 'ey', 'word': 'Key'},
        // Unit 8: Stories Items
        {'letter': 'Story', 'word': 'Farm'},
        {'letter': 'Story', 'word': 'Toy'},
        {'letter': 'Story', 'word': 'Bridge'},
      ];
    } else {
      sheetTitle = 'A–Z Alphabet & Phonics List';
      items = const [
        {'letter': 'Aa', 'word': 'Apple'},
        {'letter': 'Bb', 'word': 'Bear'},
        {'letter': 'Cc', 'word': 'Cat'},
        {'letter': 'Dd', 'word': 'Dog'},
        {'letter': 'Ee', 'word': 'Elephant'},
        {'letter': 'Ff', 'word': 'Frog'},
        {'letter': 'Gg', 'word': 'Goat'},
        {'letter': 'Hh', 'word': 'Horse'},
        {'letter': 'Ii', 'word': 'Igloo'},
        {'letter': 'Jj', 'word': 'Jam'},
        {'letter': 'Kk', 'word': 'Key'},
        {'letter': 'Ll', 'word': 'Lion'},
        {'letter': 'Mm', 'word': 'Monkey'},
        {'letter': 'Nn', 'word': 'Nest'},
        {'letter': 'Oo', 'word': 'Octopus'},
        {'letter': 'Pp', 'word': 'Panda'},
        {'letter': 'Qq', 'word': 'Queen'},
        {'letter': 'Rr', 'word': 'Robot'},
        {'letter': 'Ss', 'word': 'Sun'},
        {'letter': 'Tt', 'word': 'Tiger'},
        {'letter': 'Uu', 'word': 'Umbrella'},
        {'letter': 'Vv', 'word': 'Van'},
        {'letter': 'Ww', 'word': 'Watch'},
        {'letter': 'Xx', 'word': 'Xylophone'},
        {'letter': 'Yy', 'word': 'Yo-yo'},
        {'letter': 'Zz', 'word': 'Zebra'},
      ];
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 20,
              offset: Offset(0, -5),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified_rounded, color: Color(0xFFFFBA20), size: 24),
                    const SizedBox(width: 8),
                    Text(
                      sheetTitle,
                      style: GoogleFonts.fredoka(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                itemBuilder: (ctx, idx) {
                  final itm = items[idx];
                  final wordLower = itm['word']!.toLowerCase();
                  final imgPath = 'assets/phonics/items/$wordLower.png';

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    leading: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          imgPath,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Center(
                            child: Text(
                              itm['letter']!,
                              style: GoogleFonts.fredoka(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFFF9500),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    title: Row(
                      children: [
                        Text(
                          itm['letter']!,
                          style: GoogleFonts.fredoka(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFFF9500),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          itm['word']!,
                          style: GoogleFonts.fredoka(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                    subtitle: Text(
                      'Sound: /${itm['letter'] ?? ''}/',
                      style: GoogleFonts.fredoka(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.volume_up_rounded, color: Color(0xFFFF9500)),
                      onPressed: () {
                        speechService.speak('${itm['word']}');
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final user = session.user;
    final totalStars = user?.stars ?? 0;
    final totalTrophies = user?.trophies ?? 0;

    int completedCount = 0;
    for (final s in ['listening', 'speaking', 'reading', 'writing']) {
      if (_isSkillCompleted(s)) completedCount++;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FD),
      body: Stack(
        children: [
          LivingKidsBackground(
            showButterflies: true,
            showClouds: true,
            showSparkles: true,
            child: SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                // 1. Top Bar HUD (Back button, Stars, Trophies & Playstation Gamepad Button)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Back Button
                    InkWell(
                      onTap: () {
                        try {
                          HapticFeedback.lightImpact();
                        } catch (_) {}
                        Navigator.of(context).pop();
                      },
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        width: 44,
                        height: 44,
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
                          size: 18,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),

                    // Right: Stars, Trophies & Playstation Controller Button
                    Row(
                      children: [
                        // Stars Pill
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star_rounded, size: 17, color: Color(0xFFFFBA20)),
                              const SizedBox(width: 4),
                              Text(
                                '$totalStars',
                                style: GoogleFonts.fredoka(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Trophy Pill
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.emoji_events_rounded, size: 16, color: Color(0xFFFF9500)),
                              const SizedBox(width: 4),
                              Text(
                                '$totalTrophies',
                                style: GoogleFonts.fredoka(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Playstation Gamepad Button (Opens Games Hub)
                        InkWell(
                          onTap: () {
                            try {
                              HapticFeedback.selectionClick();
                            } catch (_) {}
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const KidsGamesHubScreen(),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(22),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: const Color(0xFFFF9500),
                                width: 2.0,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF9500).withOpacity(0.35),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.sports_esports_rounded,
                              size: 24,
                              color: Color(0xFFFF9500),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 2. Level Header & Lore (Sponge Entrance 0)
                Builder(builder: (context) {
                  final int lvlNum = widget.level.levelNumber;
                  final String levelBadge;
                  final String levelSubtitle;
                  final String mascotEmoji;
                  if (lvlNum == 2) {
                    levelBadge = 'LEVEL 2 • SHORT VOWELS ADVENTURE (a, e, i, o, u)';
                    levelSubtitle = 'Blend short vowel sounds and build real CVC words with pictures';
                    mascotEmoji = '🐱';
                  } else if (lvlNum == 3) {
                    levelBadge = 'LEVEL 3 • LONG VOWELS ADVENTURE (Magic e & Vowel Teams)';
                    levelSubtitle = 'Discover Magic e patterns, silent letters, and vowel teams';
                    mascotEmoji = '🐝';
                  } else if (lvlNum == 4) {
                    levelBadge = 'LEVEL 4 • CONSONANT BLENDS & DIGRAPHS ADVENTURE';
                    levelSubtitle = 'Master consonant blends, digraphs (ch, sh, th, wh), and endings';
                    mascotEmoji = '🐸';
                  } else if (lvlNum == 5) {
                    levelBadge = 'LEVEL 5 • ADVANCED PHONICS & STORIES SUMMIT';
                    levelSubtitle = 'Master r-controlled vowels, diphthongs, and story reading adventures';
                    mascotEmoji = '🦅';
                  } else {
                    levelBadge = 'LEVEL 1 • THE ALPHABET ADVENTURE (A–Z)';
                    levelSubtitle = 'Master letter names, letter sounds, and fun phonics vocabulary';
                    mascotEmoji = '🦁';
                  }

                  return SpongeStaggeredEntrance(
                    index: 0,
                    direction: AxisDirection.down,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  levelBadge,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                    color: const Color(0xFFB45309),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                widget.level.title,
                                style: GoogleFonts.fredoka(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                levelSubtitle,
                                style: GoogleFonts.cairo(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Mascot Icon Badge
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFFBA20).withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                            border: Border.all(
                              color: const Color(0xFFFFD54F),
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              mascotEmoji,
                              style: GoogleFonts.notoColorEmoji(fontSize: 28),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 14),

                // 3. Level Mastery Progress Bar (Sponge Entrance 1)
                SpongeStaggeredEntrance(
                  index: 1,
                  direction: AxisDirection.up,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Mastery Progress',
                              style: GoogleFonts.fredoka(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                            Text(
                              '$completedCount / 4 Skills Mastered',
                              style: GoogleFonts.fredoka(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: completedCount == 4
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFFFF9500),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: completedCount / 4.0,
                            minHeight: 8,
                            backgroundColor: const Color(0xFFF1F5F9),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              completedCount == 4
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFFF9500),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // =================================================================
                // THE 5 SIMPLIFIED STEP-BY-STEP ADVENTURE STATIONS
                // =================================================================
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Step-by-Step Adventure Path 🗺️',
                      style: GoogleFonts.cairo(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '5 Fun & Easy Stations',
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFD97706),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (_isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: CircularProgressIndicator(color: Color(0xFFFF9500)),
                    ),
                  )
                else ...[
                // Station 1: Watch & Learn
                LeoPulseHighlight(
                  isHighlightActive: _showLeoGuide,
                  borderRadius: 22,
                  child: _buildStationBanner(
                    stationNum: 1,
                    emoji: '🎬',
                    titleEn: 'Watch & Learn',
                    titleAr: 'Watch & Learn',
                    subtitle: 'Engaging phonics video, real pictures & calm pronunciation',
                    gradientColors: const [Color(0xFFFF9500), Color(0xFFFF5E3A)],
                    accentColor: const Color(0xFFFF9500),
                    isCompleted: true,
                    onTap: () {
                      if (_showLeoGuide) {
                        setState(() => _showLeoGuide = false);
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => KidsPhonicsVideoScreen(level: widget.level),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),

                // Station 2: Listen & Choose
                _buildStationBanner(
                  stationNum: 2,
                  emoji: '🎧',
                  titleEn: 'Listen & Choose',
                  titleAr: 'Listen & Choose',
                  subtitle: 'Listen to the letter sound and tap the matching picture',
                  gradientColors: const [Color(0xFF0284C7), Color(0xFF0369A1)],
                  accentColor: const Color(0xFF0284C7),
                  isCompleted: _isSkillCompleted('listening'),
                  onTap: () => _openExercise('listening'),
                ),
                const SizedBox(height: 10),

                // Station 3: Speak & Repeat
                _buildStationBanner(
                  stationNum: 3,
                  emoji: '🗣️',
                  titleEn: 'Speak & Repeat',
                  titleAr: 'Speak & Repeat',
                  subtitle: 'Speak clearly into the microphone and earn gold stars',
                  gradientColors: const [Color(0xFF10B981), Color(0xFF059669)],
                  accentColor: const Color(0xFF10B981),
                  isCompleted: _isSkillCompleted('speaking'),
                  onTap: () => _openExercise('speaking'),
                ),
                const SizedBox(height: 10),

                // Station 4: Match & Win
                _buildStationBanner(
                  stationNum: 4,
                  emoji: '🧩',
                  titleEn: 'Match & Win',
                  titleAr: 'Match & Win',
                  subtitle: 'Draw paths to connect sounds with matching pictures',
                  gradientColors: const [Color(0xFFF59E0B), Color(0xFFD97706)],
                  accentColor: const Color(0xFFD97706),
                  isCompleted: false,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => KidsMatchingGameScreen(level: widget.level),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),

                // Station 5: My Notebook
                _buildStationBanner(
                  stationNum: 5,
                  emoji: '✍️',
                  titleEn: 'My Notebook',
                  titleAr: 'My Notebook & Sketch',
                  subtitle: 'Smart handwriting notebook and coloring canvas',
                  gradientColors: const [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                  accentColor: const Color(0xFF8B5CF6),
                  isCompleted: _isSkillCompleted('writing'),
                  onTap: () => _openExercise('writing'),
                ),
                const SizedBox(height: 16),

                // Single Clean Mastery Checklist Button
                TactilePress(
                  onTap: _showMasteryChecklistModal,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF10B981).withOpacity(0.12),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                      border: Border.all(
                        color: const Color(0xFF10B981).withOpacity(0.5),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.menu_book_rounded, size: 20, color: Color(0xFF059669)),
                        const SizedBox(width: 8),
                        Text(
                          'Full Level Wordlist 📋',
                          style: GoogleFonts.cairo(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF059669),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ],

                if (completedCount >= 3) ...[
                  const SizedBox(height: 16),
                  TactilePress(
                    onTap: () {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => KidsLevelMilestoneCelebrationDialog(
                          level: widget.level,
                          nextLevelNumber: widget.level.levelNumber + 1,
                          starsEarned: 100,
                          onContinueToNextLevel: () {
                            Navigator.of(context).pop();
                            Navigator.of(context).pop();
                          },
                          onBackToMap: () {
                            Navigator.of(context).pop();
                            Navigator.of(context).pop();
                          },
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFD54F), Color(0xFFFF9100)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF9500).withOpacity(0.4),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 24),
                          const SizedBox(width: 8),
                          Text(
                            '🎉 Celebrate Level Mastery! 🏆',
                            style: GoogleFonts.cairo(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),

      // Leo Mascot Guide Overlay
      if (_showLeoGuide)
        Positioned(
          bottom: 24,
          right: 14,
          child: LeoMascotOverlay(
            message: "Welcome to ${widget.level.title}! ✨ Tap Station 1 to Watch & Learn!",
            actionLabel: "Let's Go! 🚀",
            onDismiss: () => setState(() => _showLeoGuide = false),
            onAction: () {
              setState(() => _showLeoGuide = false);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => KidsPhonicsVideoScreen(level: widget.level),
                ),
              );
            },
          ),
        )
      else
        Positioned(
          bottom: 24,
          right: 18,
          child: LeoBuddyButton(
            onTap: () {
              setState(() => _showLeoGuide = true);
            },
            hasUnread: false,
          ),
        ),
    ],
  ),
);
  }

  Widget _buildStationBanner({
    required int stationNum,
    required String emoji,
    required String titleEn,
    required String titleAr,
    required String subtitle,
    required List<Color> gradientColors,
    required Color accentColor,
    required VoidCallback onTap,
    bool isCompleted = false,
  }) {
    return TactilePress(
      onTap: () {
        try {
          HapticFeedback.selectionClick();
        } catch (_) {}
        onTap();
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isCompleted ? const Color(0xFF10B981) : accentColor.withOpacity(0.35),
            width: isCompleted ? 2.2 : 2.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isCompleted
                  ? const Color(0xFF10B981).withOpacity(0.12)
                  : accentColor.withOpacity(0.12),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
            BoxShadow(
              color: Colors.white.withOpacity(0.95),
              blurRadius: 4,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Left Emoji / Icon Box with vibrant gradient
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: gradientColors.first.withOpacity(0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 26),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Middle Titles
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'STATION $stationNum',
                          style: GoogleFonts.fredoka(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: accentColor,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        titleEn,
                        style: GoogleFonts.fredoka(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    titleAr,
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),

            // Right Status Badge / Arrow
            if (isCompleted)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle_rounded, size: 16, color: Color(0xFF10B981)),
                    const SizedBox(width: 4),
                    Text(
                      'Done',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF059669),
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentColor.withOpacity(0.08),
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: accentColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
