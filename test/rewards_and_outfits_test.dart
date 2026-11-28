import 'dart:convert';

import 'package:english_academy_app/core/services/kids_state_manager.dart';
import 'package:english_academy_app/data/models/kids_unit_model.dart';
import 'package:english_academy_app/data/models/level_model.dart';
import 'package:english_academy_app/data/models/user_model.dart';
import 'package:english_academy_app/data/repositories/progress_repository.dart';
import 'package:english_academy_app/presentation/screens/tracks/kids/kids_coloring_game_screen.dart';
import 'package:english_academy_app/presentation/screens/tracks/kids/kids_leo_wardrobe_screen.dart';
import 'package:english_academy_app/presentation/screens/tracks/kids/kids_matching_game_screen.dart';
import 'package:english_academy_app/presentation/screens/tracks/kids/kids_phonics_video_screen.dart';
import 'package:english_academy_app/presentation/screens/tracks/kids/kids_progress_journal_screen.dart';
import 'package:english_academy_app/presentation/screens/tracks/kids/kids_storybook_screen.dart';
import 'package:english_academy_app/presentation/screens/tracks/kids/kids_word_monster_screen.dart';
import 'package:english_academy_app/presentation/screens/tracks/kids/unit_media_theater_screen.dart';
import 'package:english_academy_app/presentation/widgets/effects/touchable_surface_lens.dart';
import 'package:english_academy_app/presentation/widgets/kids_clay/clay_pillow_card.dart';
import 'package:english_academy_app/presentation/widgets/kids_clay/clay_skeleton_loader.dart';
import 'package:english_academy_app/presentation/widgets/kids_clay/glass_coach_and_bubbles.dart';
import 'package:english_academy_app/presentation/widgets/kids_clay/kids_mascot_avatars.dart';
import 'package:english_academy_app/presentation/widgets/kids_clay/leo_mascot_widget.dart';
import 'package:english_academy_app/presentation/widgets/kids_clay/live_3d_hero_stage.dart';
import 'package:english_academy_app/presentation/widgets/kids_clay/precision_outfit_widgets.dart';
import 'package:english_academy_app/presentation/widgets/kids_clay/rive_mascot_widget.dart';
import 'package:english_academy_app/presentation/widgets/kids_clay/unit_picker_sheet.dart';
import 'package:english_academy_app/presentation/widgets/kids_level_milestone_celebration_dialog.dart';
import 'package:english_academy_app/presentation/widgets/rewards/celebration_dialogs.dart';
import 'package:english_academy_app/presentation/widgets/rewards/chest_reward_dialog.dart';
import 'package:english_academy_app/presentation/widgets/rewards/interactive_3d_trophy.dart';
import 'package:english_academy_app/presentation/widgets/rewards/realistic_star_widgets.dart';
import 'package:english_academy_app/presentation/widgets/rewards/realistic_treasure_chest.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

LevelModel _sampleLevel({int number = 1, String track = 'kids'}) {
  const now = '2026-01-01T00:00:00.000Z';
  return LevelModel(
    id: '${track}_lvl_$number',
    track: track,
    levelNumber: number,
    title: 'Alphabet Island',
    mapX: 0.5,
    mapY: 0.5,
    isUnlockedByDefault: true,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('KidsStateManager Coins, Magic Star Chest & Explorer Ranks', () {
    test('Tracks Magic Star Chest 50-star pool, claims, and bonus coins', () async {
      final state = KidsStateManager.instance;
      await state.init();
      await state.saveExplorerSetup(
        buddyId: 'fox',
        outfits: const {'hat': 'safari', 'glasses': null, 'cape': null, 'boots': null, 'badge': null},
        coins: 250,
        ownedOutfits: const {'safari', 'cool'},
      );

      final initialClaims = state.getStarChestClaims();
      final initialPool = state.getStarChestPool();
      final needed = KidsStateManager.starChestTarget;

      await state.addStarsToChestPool(needed);
      expect(state.getStarChestPool(), initialPool + needed);
      expect(state.isStarChestReady(), isTrue);

      final coinsBeforeClaim = state.getExplorerCoins();
      await state.claimStarChest(bonusCoins: 95);

      expect(state.getStarChestClaims(), initialClaims + 1);
      expect(state.getStarChestPool(), initialPool);
      expect(state.getExplorerCoins(), coinsBeforeClaim + 95);
    });

    test('Unlocks wardrobe outfits and computes tiered Explorer ranks', () async {
      final state = KidsStateManager.instance;
      await state.init();

      await state.unlockOutfit('crown');
      expect(state.getOwnedOutfits().contains('crown'), isTrue);

      expect(state.getExplorerRank(0).title, 'Rookie Explorer');
      expect(state.getExplorerRank(50).title, 'Star Scout');
      expect(state.getExplorerRank(150).title, 'Island Adventurer');
      expect(state.getExplorerRank(300).title, 'Phonics Champion');
      expect(state.getExplorerRank(500).title, 'Grand Legend');
      expect(state.getExplorerRank(600).progress, 1.0);
    });
  });

  group('Bundled Offline Lottie Celebration Assets', () {
    testWidgets('celebration_burst.json and star_pop.json load as valid Lottie JSON', (tester) async {
      final burstRaw = await rootBundle.loadString('assets/lottie/celebration_burst.json');
      final starRaw = await rootBundle.loadString('assets/lottie/star_pop.json');

      final burstJson = jsonDecode(burstRaw) as Map<String, dynamic>;
      final starJson = jsonDecode(starRaw) as Map<String, dynamic>;

      expect(burstJson['layers'], isA<List<dynamic>>());
      expect((burstJson['layers'] as List<dynamic>).isNotEmpty, isTrue);
      expect(starJson['layers'], isA<List<dynamic>>());
      expect((starJson['layers'] as List<dynamic>).isNotEmpty, isTrue);
    });
  });

  group('Characters & Precision 3D Outfits', () {
    testWidgets('Renders all precision outfits and upgraded characters cleanly', (tester) async {
      const outfitIds = [
        'safari',
        'wizard',
        'crown',
        'cool',
        'hero',
        'wings',
        'star',
        'boot_left',
        'boot_right',
        'rainbow_boots',
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  Wrap(
                    children: [
                      for (final id in outfitIds)
                        RealisticOutfitPiece(outfitId: id, width: 52),
                    ],
                  ),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ExplorerFoxAvatar(
                        width: 96,
                        height: 120,
                        equippedHat: 'crown',
                        equippedGlasses: 'cool',
                        equippedCape: 'wings',
                        equippedBoots: 'rainbow_boots',
                        equippedBadge: 'star',
                      ),
                      ExplorerLionAvatar(
                        width: 96,
                        height: 120,
                        isThinking: true,
                        equippedHat: 'wizard',
                        equippedCape: 'hero',
                      ),
                      ExplorerMonsterAvatar(
                        width: 96,
                        height: 120,
                        equippedHat: 'safari',
                        equippedCape: 'wings',
                      ),
                    ],
                  ),
                  const LeoMascotWidget(
                    size: 96,
                    equippedHat: 'crown',
                    equippedGlasses: 'cool',
                    equippedCape: 'hero',
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExplorerFoxAvatar), findsOneWidget);
      expect(find.byType(ExplorerLionAvatar), findsOneWidget);
      expect(find.byType(ExplorerMonsterAvatar), findsOneWidget);
      expect(find.byType(RealisticOutfitPiece), findsWidgets);
    });
  });

  group('3D Chests, Stars & Celebration Dialogs', () {
    testWidgets('RealisticTreasureChest & Stars render across every ChestTier and state', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Row(
                  children: [
                    RealisticTreasureChest(tier: ChestTier.bronze, size: 72),
                    RealisticTreasureChest(tier: ChestTier.silver, size: 72, isLocked: true),
                    RealisticTreasureChest(tier: ChestTier.gold, size: 72, isReadyToOpen: true),
                    RealisticTreasureChest(tier: ChestTier.rainbow, size: 72, isOpen: true),
                  ],
                ),
                Row(
                  children: [
                    Realistic3DStar(size: 36, shimmer: true),
                    Realistic3DStar(size: 36, earned: false),
                    GoldCoin3DBadge(size: 32),
                  ],
                ),
                SequentialStarsBurst(earnedStars: 3, starSize: 32, playSound: false),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RealisticTreasureChest), findsNWidgets(4));
      expect(find.byType(SequentialStarsBurst), findsOneWidget);
    });

    testWidgets('EpicChestOpeningDialog opens on tap, reveals rewards, and collects', (tester) async {
      bool? dialogResult;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    dialogResult = await showDialog<bool>(
                      context: context,
                      builder: (_) => const EpicChestOpeningDialog(
                        payload: ChestRewardPayload(
                          tier: ChestTier.rainbow,
                          title: 'LEGENDARY CHEST!',
                          subtitle: 'Test Island Bonus',
                          coins: 120,
                          stars: 45,
                          unlockedOutfitId: 'crown',
                          unlockedOutfitName: 'Royal Crown',
                        ),
                      ),
                    );
                  },
                  child: const Text('Open Dialog'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('TAP CHEST TO UNLOCK! ✨'), findsOneWidget);

      await tester.tap(find.byType(RealisticTreasureChest));
      await tester.pumpAndSettle();

      expect(find.text('LEGENDARY CHEST!'), findsOneWidget);
      expect(find.text('COINS'), findsOneWidget);
      expect(find.text('STARS'), findsOneWidget);
      expect(find.text('NEW GEAR'), findsOneWidget);
      expect(find.text('Royal Crown'), findsOneWidget);

      await tester.tap(find.text('COLLECT REWARDS! 🪙'));
      await tester.pumpAndSettle();

      expect(dialogResult, isTrue);
    });

    testWidgets('Skill, Youth, and Level Milestone celebration dialogs render cleanly', (tester) async {
      const dummyUser = UserModel(
        id: 'u1',
        fullName: 'Hero Kid',
        username: 'hero',
        pinHash: 'h',
        pinSalt: 's',
        stars: 120,
        trophies: 2,
        currentKidsLevel: 2,
        currentYouthLevel: 2,
        createdAt: '2026-01-01T00:00:00.000Z',
        updatedAt: '2026-01-01T00:00:00.000Z',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const StreakComboCelebrationBanner(streakCount: 3, bonusCoins: 15),
                  EpicSkillVictoryDialog(
                    title: 'LISTENING MASTERED!',
                    subtitle: 'Awesome phonics work!',
                    starsEarned: 25,
                    coinsEarned: 30,
                    onDone: () {},
                  ),
                  EpicYouthVictoryDialog(
                    result: const LevelUnlockResult(
                      isSkillCompleted: true,
                      isLevelUnlocked: true,
                      newLevelNumber: 2,
                      starsEarned: 25,
                      totalStars: 120,
                      totalTrophies: 2,
                      updatedUser: dummyUser,
                    ),
                    level: _sampleLevel(number: 1, track: 'youth'),
                    skill: 'reading',
                    onDone: () {},
                  ),
                  KidsLevelMilestoneCelebrationDialog(
                    level: _sampleLevel(number: 1, track: 'kids'),
                    nextLevelNumber: 2,
                    starsEarned: 60,
                    coinsEarned: 75,
                    onContinueToNextLevel: () {},
                    onBackToMap: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('LISTENING MASTERED!'), findsOneWidget);
      expect(find.text('PROTOCOL COMPLETE'), findsOneWidget);
      expect(find.text('TROPHY: +1 UNLOCKED'), findsOneWidget);
      expect(find.text('LEVEL 1 COMPLETE! 🎉'), findsOneWidget);
    });
  });

  group('Wardrobe Shop Standalone Buddies & Bespoke Per-Character Gear', () {
    testWidgets('KidsLeoWardrobeScreen isolates Fox gear from Lion and unlocks bespoke Fox Forest Cloak', (tester) async {
      await tester.runAsync(() async {
        await KidsStateManager.instance.setExplorerUserName('Mohamed');
        await KidsStateManager.instance.saveBuddyOutfits(
          'lion',
          const {'hat': 'lion_safari_hat', 'glasses': null, 'cape': null, 'boots': null, 'badge': null},
        );
        await KidsStateManager.instance.saveExplorerSetup(
          buddyId: 'fox',
          outfits: const {'hat': 'fox_leaf_cap', 'glasses': null, 'cape': null, 'boots': null, 'badge': null},
          coins: 265,
          ownedOutfits: const {'fox_leaf_cap', 'fox_sun_specs'},
        );
      });

      await tester.binding.setSurfaceSize(const Size(360, 760));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(
          home: KidsLeoWardrobeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Standalone: ONLY Fox renders on stage right now (no simultaneous Lion/Monster)
      expect(find.byKey(const ValueKey('buddy_fox')), findsOneWidget);
      expect(find.byKey(const ValueKey('buddy_lion')), findsNothing);
      expect(find.text('Hi Mohamed!'), findsOneWidget);
      expect(find.text('265'), findsOneWidget);
      expect(find.text('Forest Hero Cloak'), findsOneWidget);

      await tester.ensureVisible(find.text('Forest Hero Cloak'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Forest Hero Cloak'));
      await tester.pumpAndSettle();

      expect(KidsStateManager.instance.getExplorerCoins(), 165);
      expect(KidsStateManager.instance.getOwnedOutfits().contains('fox_emerald_cape'), isTrue);
      expect(KidsStateManager.instance.getEquippedOutfitsForBuddy('fox')['cape'], 'fox_emerald_cape');
      // Verify Lion stayed clean without inheriting Fox's cape!
      expect(KidsStateManager.instance.getEquippedOutfitsForBuddy('lion')['cape'], isNull);

      // Switching to Leo shows ONLY standalone Lion & Lion's bespoke outfits
      await tester.tap(find.text('Leo'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('buddy_lion')), findsOneWidget);
      expect(find.byKey(const ValueKey('buddy_fox')), findsNothing);
      expect(find.text('Brave Lion Mantle'), findsOneWidget);
    });
  });

  group('Personalization, Glass Coach, Full Text & Unit Theater / Journal', () {
    testWidgets('ClaySpeechBubble wraps long text without clipping & Coach/Mistake/Journal/Cinema render cleanly', (tester) async {
      await tester.runAsync(() async {
        await KidsStateManager.instance.setExplorerUserName('Mohamed');
        await KidsStateManager.instance.recordMistake(
          levelNumber: 1,
          skill: 'Listening',
          question: 'Which word starts with the letter B?',
          chosenAnswer: 'Cat',
          correctAnswer: 'Bat',
          tip: 'Listen for the /b/ sound at the beginning of Bat.',
        );
      });

      final longQuestion =
          'This is a complete multi-word sentence question that must wrap cleanly across multiple lines without cutting off anywhere.';
      final unit1 = KidsUnitsCatalog.getUnitsForLevel(1).first;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    ClaySpeechBubble(
                      prefixText: longQuestion,
                      onAudioTap: () {},
                    ),
                    FloatingGlassCoachOverlay(
                      title: 'Guide',
                      message: KidsStateManager.instance.personalizedMessage(
                        'Tap the glowing unit!',
                      ),
                    ),
                    RepeatedMistakeDialog(
                      questionText: longQuestion,
                      chosenAnswer: 'Cat',
                      explanationText: 'Look at the starting letter.',
                    ),
                    SizedBox(
                      width: 110,
                      height: 110,
                      child: RiveMascotWidget.sobo(width: 100, height: 100),
                    ),
                    SizedBox(
                      height: 460,
                      child: UnitMediaTheaterScreen(unit: unit1),
                    ),
                    const SizedBox(
                      height: 460,
                      child: KidsProgressJournalScreen(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text(longQuestion), findsWidgets);
      expect(find.textContaining('Hello Mohamed! Tap the glowing unit!'), findsOneWidget);
      expect(find.textContaining('Mohamed\'s Explorer Journal'), findsOneWidget);
      expect(find.textContaining('Unit 1 Theater'), findsOneWidget);
    });
  });

  group('3D Trophy Vault, Hero Stage, Touchable Lens & Skeletons', () {
    testWidgets('Interactive3DTrophyShowcase renders all 3D models and spins on drag', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  Interactive3DTrophyShowcase(totalStars: 320),
                  TouchableSurfaceLens(
                    child: SizedBox(
                      width: 220,
                      height: 160,
                      child: Live3DHeroStage(
                        child: Icon(Icons.star_rounded, size: 48),
                      ),
                    ),
                  ),
                  AcademyLoadingSkeleton(darkMode: true, label: 'Loading Grid...'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('3D Trophy Vault ✨'), findsOneWidget);
      expect(find.text('UNLOCKED'), findsOneWidget);

      await tester.drag(find.byType(Interactive3DTrophyMesh), const Offset(80, -25));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Legend Crown'));
      await tester.pumpAndSettle();
      expect(find.text('Drag Legend Crown to spin 360°!'), findsOneWidget);
    });
  });

  group('Viewport Clamping, Wardrobe Fit, Sobo Moods & Success Banner', () {
    testWidgets('BuddyThoughtBubbleAnchor clamps overlay cleanly within viewport at left and right edges', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const leftMsg = 'Left edge tip: tap any unlocked island to explore its eight units!';
      const rightMsg = 'Right edge tip: win Sobo quests and bridge chests along the trail!';

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                Positioned(
                  left: 4,
                  bottom: 24,
                  child: BuddyThoughtBubbleAnchor(
                    key: ValueKey('left_anchor'),
                    message: leftMsg,
                    autoHintOnMount: false,
                  ),
                ),
                Positioned(
                  right: 4,
                  bottom: 24,
                  child: BuddyThoughtBubbleAnchor(
                    key: ValueKey('right_anchor'),
                    message: rightMsg,
                    autoHintOnMount: false,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('left_anchor')));
      await tester.pump(const Duration(milliseconds: 250));

      final leftRect = tester.getRect(find.text(leftMsg));
      expect(leftRect.left, greaterThanOrEqualTo(14.0));
      expect(leftRect.right, lessThanOrEqualTo(376.0));
      expect(leftRect.top, greaterThanOrEqualTo(12.0));

      await tester.tap(find.byKey(const ValueKey('left_anchor')));
      await tester.pump(const Duration(milliseconds: 250));

      await tester.tap(find.byKey(const ValueKey('right_anchor')));
      await tester.pump(const Duration(milliseconds: 250));

      final rightRect = tester.getRect(find.text(rightMsg));
      expect(rightRect.left, greaterThanOrEqualTo(14.0));
      expect(rightRect.right, lessThanOrEqualTo(376.0));
      expect(rightRect.top, greaterThanOrEqualTo(12.0));
    });

    testWidgets('Wardrobe stage avatar sits below switcher bar without overlapping', (tester) async {
      await tester.runAsync(() async {
        await KidsStateManager.instance.saveExplorerSetup(
          buddyId: 'fox',
          outfits: const {'hat': 'fox_leaf_cap', 'glasses': 'fox_sun_specs', 'cape': null, 'boots': null, 'badge': null},
          coins: 200,
          ownedOutfits: const {'fox_leaf_cap', 'fox_sun_specs'},
        );
      });

      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MaterialApp(home: KidsLeoWardrobeScreen()));
      await tester.pumpAndSettle();

      final leoChipRect = tester.getRect(find.text('Leo'));
      final foxStageRect = tester.getRect(find.byKey(const ValueKey('buddy_fox')));
      expect(foxStageRect.top, greaterThanOrEqualTo(leoChipRect.bottom));
      expect(tester.takeException(), isNull);
    });

    testWidgets('AnswerSuccessFeedbackCard and all SoboMood variants render without overflow', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const AnswerSuccessFeedbackCard(
                    earnedStars: 15,
                    bonusCoins: 10,
                    headline: 'Hello Mohamed! Every word shines brightly!',
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final mood in SoboMood.values)
                        SizedBox(
                          width: 72,
                          height: 72,
                          child: RiveMascotWidget.sobo(
                            width: 72,
                            height: 72,
                            mood: mood,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('GREAT JOB! ✨'), findsOneWidget);
      expect(find.text('+15 Stars'), findsOneWidget);
      expect(find.text('+10'), findsOneWidget);
      expect(find.byType(RiveMascotWidget), findsNWidgets(SoboMood.values.length));
      expect(tester.takeException(), isNull);
    });
  });

  group('Transparent Filled Chests, UnitPickerSheet, Word Buddy & Unit-Scoped Games', () {
    testWidgets('UnitPickerSheet lets user pick current Unit or choose another unlocked Unit', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final units = KidsUnitsCatalog.getUnitsForLevel(1);
      KidsUnitSpec? picked;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    picked = await UnitPickerSheet.show(
                      context: context,
                      levelNumber: 1,
                      gameTitle: 'Word Buddy',
                      gameEmoji: '🦊',
                      accentColor: const Color(0xFFE11D48),
                      units: units,
                      activeUnitNumber: 3,
                      isAdmin: false,
                    );
                  },
                  child: const Text('Pick Unit'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Pick Unit'));
      await tester.pumpAndSettle();

      expect(find.textContaining('CURRENT: UNIT 3'), findsOneWidget);
      await tester.tap(find.text('Unit 2'));
      await tester.pumpAndSettle();

      expect(picked?.unitNumber, 2);
    });

    testWidgets('KidsWordMonsterScreen displays active dressed Fox/Lion buddy & scopes puzzles by unit', (tester) async {
      await tester.runAsync(() async {
        await KidsStateManager.instance.saveExplorerSetup(
          buddyId: 'fox',
          outfits: const {'hat': 'fox_leaf_cap', 'glasses': 'fox_sun_specs', 'cape': null, 'boots': null, 'badge': null},
          coins: 100,
          ownedOutfits: const {'fox_leaf_cap', 'fox_sun_specs'},
        );
      });

      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final lvl1 = _sampleLevel(number: 1);
      final unit3 = KidsUnitsCatalog.getUnitsForLevel(1)[2]; // Unit 3: Gg, Hh, Ii (Goat)

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: KidsWordMonsterScreen(
              level: lvl1,
              unit: unit3,
              unitTitle: 'Unit 3: ${unit3.title}',
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.byType(ActiveExplorerAvatar), findsOneWidget);
      expect(find.byType(ExplorerFoxAvatar), findsOneWidget);
      expect(find.byType(RealisticOutfitPiece), findsWidgets);
      expect(find.text('Unit 3: Gg • Hh • Ii'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Matching, Coloring, Phonics TV & Storybook scope strictly to selected Unit', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final lvl1 = _sampleLevel(number: 1);
      final unit3 = KidsUnitsCatalog.getUnitsForLevel(1)[2]; // Unit 3: Goat, Hat, Igloo

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: KidsColoringGameScreen(level: lvl1, unit: unit3),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.textContaining('Goat'), findsWidgets);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: KidsMatchingGameScreen(level: lvl1, unit: unit3),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Gg'), findsOneWidget);
      expect(find.textContaining('Goat'), findsWidgets);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: KidsPhonicsVideoScreen(level: lvl1, unit: unit3),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.textContaining('Unit 3'), findsWidgets);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: KidsStorybookScreen(level: lvl1, unit: unit3),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.textContaining('Unit 3: Goat'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Opened EpicChestOpeningDialog renders overflowing coins/stars with transparent chest', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EpicChestOpeningDialog(
              payload: ChestRewardPayload(
                tier: ChestTier.gold,
                title: 'GOLD REWARD!',
                subtitle: 'Unit 4 Chest',
                coins: 75,
                stars: 25,
                alreadyOpened: true,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(RealisticTreasureChest), findsOneWidget);
      expect(find.byType(GoldCoin3DBadge), findsWidgets);
      expect(find.byType(Realistic3DStar), findsWidgets);
      expect(find.text('GOLD REWARD!'), findsNothing); // alreadyOpened shows 'REWARDS COLLECTED! 💎'
      expect(find.text('REWARDS COLLECTED! 💎'), findsOneWidget);
    });
  });
}
